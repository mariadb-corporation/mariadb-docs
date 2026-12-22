#!/bin/bash


if [ $# -ne 1 ]
then
    echo "USAGE: $0 VERSION"
    exit 1
fi

# Script location
DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

version=$1

# Many issues, in particular those of vulnerabilities, are visible only when
# logged in. Jira does not report that it left some out, so an API token is
# required. Its setup is described in .claude/README.md, Setup, step 3.
JIRA="https://mariadb.atlassian.net"
email=${JIRA_EMAIL:-$(git config user.email)}
api_token=${JIRA_API_TOKEN:-$(cat "${JIRA_API_TOKEN_FILE:-$HOME/.config/mariadb-jira/api-token}" 2>/dev/null)}

if [ "$email" == "" ] || [ "$api_token" == "" ]
then
    echo "error: No email or API token for $JIRA, see .claude/README.md, Setup, step 3." >&2
    exit 1
fi

# The credentials are passed in a config file, to keep them out of the process list.
function jira_get()
{
    curl --silent --show-error --fail --get \
         --config <(printf 'user = "%s:%s"\n' "$email" "$api_token") "$@"
}

# With an invalid token, a search succeeds but returns only the public issues.
# This request is one that then fails.
if ! jira_get "$JIRA/rest/api/2/myself" > /dev/null
then
    echo "error: Could not log in to $JIRA as $email, has the API token expired?" >&2
    exit 1
fi

jql="project = MXS AND status = Closed AND fixVersion = $version"
fields="summary,issuetype,resolution,labels,description,customfield_10274,customfield_10273"

# Jira returns the issues in pages, each with a token for fetching the next one.
# The pages are passed as such to process.py, which checks that none is missing.
pages=""
token=""

while true
do
    page=$(jira_get "$JIRA/rest/api/2/search/jql" \
                    --data-urlencode "jql=$jql" \
                    --data "fields=$fields" \
                    --data "maxResults=100" \
                    ${token:+--data-urlencode "nextPageToken=$token"})

    if [ $? -ne 0 ]
    then
        echo "error: Could not fetch the issues of $version from Jira." >&2
        exit 1
    fi

    pages+="$page"$'\n'
    token=$(printf '%s\n' "$page" | python3 -c 'import json, sys; print(json.load(sys.stdin).get("nextPageToken") or "")')

    if [ $? -ne 0 ]
    then
        echo "error: Jira returned something else than JSON for $version." >&2
        exit 1
    fi

    if [ "$token" == "" ]
    then
        break
    fi
done

printf '%s' "$pages" | $DIR/process.py
