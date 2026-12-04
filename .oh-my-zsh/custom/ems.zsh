# EMS AWS session helpers
#
# mfa <group> <site> [force]      刷新该 group/site 的 credential 并切到当前 shell
# ssm <group> <site> [force]      确保 credential 有效（需要时自动登录）后打开 SSM session
# sql <group> <site> [mysql args] SSM port-forward 到 RDS，密码运行时从 Secrets Manager 取
#
# group: ems | crem
#   ems: stg | beta | us | emea | anz | sg | jp | in | uae | uk | id
#   crem: int

# Drop any stale same-name aliases so the function definitions below parse cleanly.
unalias mfa ssm 2>/dev/null

# Resolve site -> _instance / _region / _role
_ems_resolve() {
    local site=$1
    case $site in
        stg)  _instance=i-00d8faba1d2f087fd; _region=us-east-1;      _role=arn:aws:iam::705660153833:role/AAD-RD    ;;
        beta) _instance=i-074902495d2f64c34; _region=us-east-1;      _role=arn:aws:iam::875593617141:role/AAD-ADMIN ;;
        us)   _instance=i-0b99057b26248f7d0; _region=us-east-1;      _role=arn:aws:iam::577395172571:role/AAD-RD    ;;
        emea) _instance=i-048680e6b44f96bf0; _region=eu-central-1;   _role=arn:aws:iam::577395172571:role/AAD-RD    ;;
        anz)  _instance=i-08ac3976ea0efbb43; _region=ap-southeast-2; _role=arn:aws:iam::577395172571:role/AAD-RD    ;;
        sg)   _instance=i-0abaf9451328cfb16; _region=ap-southeast-1; _role=arn:aws:iam::577395172571:role/AAD-RD    ;;
        jp)   _instance=i-04753409a135ef95d; _region=ap-northeast-1; _role=arn:aws:iam::856546033864:role/AAD-RD    ;;
        in)   _instance=i-061a39959ee3b7667; _region=ap-south-1;     _role=arn:aws:iam::622359799604:role/AAD-RD    ;;
        id)   _instance=i-0fd6a5a3549df794d; _region=ap-southeast-3; _role=arn:aws:iam::236782813626:role/AAD-RD    ;;
        uae)  _instance=i-0e34a18e669c63ca6; _region=me-central-1;   _role=arn:aws:iam::677760766808:role/AAD-RD    ;;
        uk)   _instance=i-06acead7831fbacca; _region=eu-west-2;      _role=arn:aws:iam::928298483927:role/AAD-RD    ;;
        *)    echo "not support site: $site" >&2; return 1 ;;
    esac
}

# Resolve crem site -> _instance / _region / _role (+ _sql_* 用于 sql 命令)
# int = AWS Organizations 账号 018946425481（账号别名 crem-int）
_crem_resolve() {
    local site=$1
    case $site in
        int)
            _instance=i-0521bc8f932057236; _region=us-east-1; _role=arn:aws:iam::018946425481:role/AAD-RD
            _sql_host=crq-int-rds-shard1-us-east-1.cluster-ca3wgaa8gelh.us-east-1.rds.amazonaws.com
            _sql_user=crqadmin; _sql_port=3306; _sql_local_port=13306
            _sql_pass=${CREM_INT_DB_PASSWORD} ;;   # 密码写在 ~/.zshrc：export CREM_INT_DB_PASSWORD=...
        *)
            echo "not support site: crem/$site" >&2
            return 1 ;;
    esac
}

# 按 group 分派到各自的 resolver；AWS profile 名 = <group>-<site>，group 之间互不撞名
_my_dispatch() {
    local group=$1 site=$2
    if [[ -z $group || -z $site ]]; then
        echo "usage: mfa|ssm <group> <site> [force]" >&2
        echo "       sql <group> <site> [mysql args...]" >&2
        echo "  group: ems | crem" >&2
        return 1
    fi
    _instance= _region= _role=
    _sql_host= _sql_user= _sql_port= _sql_local_port= _sql_pass=
    _profile="$group-$site"
    case $group in
        ems) _ems_resolve "$site" ;;
        crem) _crem_resolve "$site" ;;
        *)   echo "not support group: $group (ems | crem)" >&2; return 1 ;;
    esac
}

# Refresh credential for a group/site and switch the current shell to it.
mfa() {
    local group=$1 site=$2 force=$3
    _my_dispatch "$group" "$site" || return 1
    if [[ "$force" != "force" ]] && aws sts get-caller-identity --profile "$_profile" >/dev/null 2>&1; then
        echo "[$group/$site] credential 仍有效，跳过登录（强制刷新：mfa $group $site force）"
    else
        AZURE_DEFAULT_ROLE_ARN=$_role aws-azure-login --profile "$_profile" --force-refresh --no-sandbox --mode=gui || return 1
    fi
    export AWS_PROFILE="$_profile"
    echo "AWS_PROFILE=$_profile  ($group/$site)"
}

# Ensure credential is valid (login if needed) then open an SSM session.
ssm() {
    local group=$1 site=$2 force=$3
    _my_dispatch "$group" "$site" || return 1
    mfa "$group" "$site" "$force" || return 1
    aws ssm start-session --profile "$_profile" --target "$_instance" --region "$_region"
}

# 一条命令进 mysql：SSM port-forward 到 RDS，密码取自环境变量
# sql <group> <site> [mysql args...]    例：sql crem int -e 'select 1'
sql() {
    local group=$1 site=$2
    shift 2
    _my_dispatch "$group" "$site" || return 1
    if [[ -z $_sql_host ]]; then
        echo "no mysql config for $group/$site" >&2
        return 1
    fi
    mfa "$group" "$site" || return 1

    local pw user tunnel i ok
    pw=${_sql_pass:-$SQL_PASSWORD}
    user=$_sql_user
    [[ -n $pw ]] || {
        echo "没配密码：在 ~/.zshrc 里 export CREM_INT_DB_PASSWORD=..." >&2
        return 1; }

    # 隧道输出留档：session 意外断掉时能看出是谁关的
    local tlog=${TMPDIR:-/tmp}/ems-ssm-$_profile.log
    : >"$tlog"
    aws ssm start-session --profile "$_profile" --region "$_region" --target "$_instance" \
        --document-name AWS-StartPortForwardingSessionToRemoteHost \
        --parameters "host=$_sql_host,portNumber=$_sql_port,localPortNumber=$_sql_local_port" \
        >"$tlog" 2>&1 &
    tunnel=$!

    for i in {1..60}; do
        if nc -z 127.0.0.1 "$_sql_local_port" >/dev/null 2>&1; then ok=1; break; fi
        if ! kill -0 "$tunnel" 2>/dev/null; then
            echo "port-forward 起不来（$group/$site：检查 SSM 权限 / 堡垒机 / 安全组）" >&2
            tail -3 "$tlog" >&2
            return 1
        fi
        sleep 0.5
    done
    if [[ -z $ok ]]; then
        kill "$tunnel" 2>/dev/null
        echo "port-forward 30s 内没通（localhost:$_sql_local_port）" >&2
        tail -3 "$tlog" >&2
        return 1
    fi

    MYSQL_PWD=$pw mysql -h 127.0.0.1 -P "$_sql_local_port" -u "$user" --default-character-set=utf8mb4 "$@"
    local rc=$?
    if (( rc != 0 )); then
        echo "mysql 退出码 $rc；若是 1045 Access denied，说明 ~/.zshrc 里的 CREM_INT_DB_PASSWORD 过期" >&2
    fi
    if ! kill -0 "$tunnel" 2>/dev/null; then
        echo "SSM 隧道已断（不是 mysql 自身断开），session 输出：" >&2
        sed 's/^/  /' "$tlog" >&2
    fi
    kill "$tunnel" 2>/dev/null
    wait "$tunnel" 2>/dev/null
    return $rc
}
