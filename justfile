# Show the available recipes when just is invoked without arguments
[private]
default:
    @just --list

# Install the development dependencies and the git pre-commit hooks
[group('dev')]
install-dev:
    uv sync --all-groups --all-extras
    uv run prek install

# Build the HTML documentation with sphinx
[group('dev')]
doc:
    uv run sphinx-build documentation build/sphinx/html

# Describe the current change for the users and the administrators, in a changelog fragment
[group('dev')]
changelog:
    uv run scriv create --edit

# Move the changelog fragments into the CHANGELOG, under the version set in pyproject.toml
[group('release')]
changelog-collect:
    uv run scriv collect --edit
    uv run python scripts/changelog_migration_head.py

# Refresh the translation catalogs from the code, end to end
[group('translation')]
translation: translation-extract translation-update translation-compile

# Collect the translatable strings from the code and templates into the .pot catalog
[group('translation')]
translation-extract:
    uv run pybabel extract --omit-header --mapping-file pyproject.toml --output-file web/translations/messages.pot --keywords lazy_gettext web

# Merge the .pot catalog into the per-language .po files
[group('translation')]
translation-update:
    uv run pybabel update --input-file web/translations/messages.pot --output-dir web/translations --no-fuzzy-matching

# Build the binary .mo catalogs actually read at runtime
[group('translation')]
translation-compile:
    uv run pybabel compile --directory web/translations

migration-db := justfile_directory() / "build" / "migration.sqlite"

# Generate a migration script from the model changes
[group('dev')]
migration +message:
    mkdir -p build
    rm -f {{quote(migration-db)}}
    SQLALCHEMY_DATABASE_URI=sqlite:///{{migration-db}} uv run b3desk --env-file web/tests/fixtures/web.env.test db upgrade --directory web/migrations
    SQLALCHEMY_DATABASE_URI=sqlite:///{{migration-db}} uv run b3desk --env-file web/tests/fixtures/web.env.test db migrate --directory web/migrations -m {{quote(message)}}

# Run the test suite, spread over all the available CPUs
[group('test')]
test:
    uv run pytest -nauto

# Check that the changes against the upstream main branch are fully covered by tests
[group('test')]
diff-cover:
    git fetch https://github.com/numerique-gouv/b3desk.git main
    uv run pytest -nauto --cov --cov-report=xml
    uv run diff-cover coverage.xml --compare-branch=FETCH_HEAD --fail-under=100

# Create the Canaille admin account, admin group and B3Desk OIDC client
[group('dev')]
canaille-init:
    #!/usr/bin/env bash
    set -euo pipefail
    docker compose up -d canaille
    canaille() { docker compose exec -T canaille canaille "$@"; }
    canaille install
    if canaille get user --user-name admin | grep '"user_name"' >/dev/null; then
        echo "Canaille already initialized"
        exit 0
    fi
    canaille create user --user-name admin --password admin \
        --emails admin@mydomain.example --given-name George \
        --family-name Abitbol --formatted-name "George Abitbol"
    canaille create group --display-name admin --members admin
    canaille create client --client-id b3desk --client-secret b3desk \
        --client-name b3desk --client-uri http://b3desk.localhost:5000 \
        --contacts admin@mydomain.example \
        --redirect-uris http://b3desk.localhost:5000/oidc_callback \
        --post-logout-redirect-uris http://b3desk.localhost:5000/logout \
        --grant-types authorization_code --response-types code \
        --scope openid --scope profile --scope email --scope groups \
        --token-endpoint-auth-method client_secret_post
