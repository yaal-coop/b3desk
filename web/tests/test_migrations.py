from pathlib import Path

from b3desk.models import db
from flask_migrate import downgrade
from flask_migrate import upgrade
from sqlalchemy import text

MIGRATIONS_DIR = str(Path(__file__).parent.parent / "migrations")


def test_migrations(app):
    """Test applying all migrations, downgrade to base, then upgrade again."""
    with app.app_context():
        downgrade(directory=MIGRATIONS_DIR, revision="base")
        upgrade(directory=MIGRATIONS_DIR)


def test_create_favorite_table(app, user, meeting):
    """Test migrations, downgrade to a1b2c3d4e5f6, then upgrade again for creating favorite_meetings table with values."""
    with app.app_context():
        downgrade(directory=MIGRATIONS_DIR, revision="a1b2c3d4e5f6")
        upgrade(directory=MIGRATIONS_DIR)


def test_includelist_is_filled_with_existing_group_members(client_app, user, group):
    """Test migration 15f860af6e2b copies existing group members into the include list."""
    group.members.append(user)
    db.session.commit()
    expected = [(user.id, group.id)]
    # Release the session's transaction so the migration can alter tables.
    db.session.close()
    downgrade(directory=MIGRATIONS_DIR, revision="a3203f74e042")
    upgrade(directory=MIGRATIONS_DIR)
    rows = db.session.execute(text("SELECT user_id, group_id FROM includelist")).all()
    assert rows == expected
