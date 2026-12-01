# The service user of the HTTPWall script.
EAPI=8

inherit acct-user

DESCRIPTION="User for the HTTPWall script"
ACCT_USER_ID=-1
ACCT_USER_GROUPS=( httpwall httpwall-admin )
ACCT_USER_HOME=/var/lib/httpwall

acct-user_add_deps
