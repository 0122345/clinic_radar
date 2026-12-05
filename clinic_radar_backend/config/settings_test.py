from .settings import *  # noqa: F401,F403

# Lets the suite run on machines without Postgres credentials; production stays on Postgres.
DATABASES = {"default": {"ENGINE": "django.db.backends.sqlite3", "NAME": ":memory:"}}
PASSWORD_HASHERS = ["django.contrib.auth.hashers.MD5PasswordHasher"]
SECURE_SSL_REDIRECT = False
