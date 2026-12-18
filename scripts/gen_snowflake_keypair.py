import os, sys
from pathlib import Path
from cryptography.hazmat.primitives import serialization
from cryptography.hazmat.primitives.asymmetric import rsa

passphrase = os.environ.get("SNOWFLAKE_PRIVATE_KEY_PASSPHRASE")
if not passphrase:
    sys.exit("SNOWFLAKE_PRIVATE_KEY_PASSPHRASE is not set. Redo Step 1.")

priv_path = Path(os.environ["SNOWFLAKE_PRIVATE_KEY_PATH"])
pub_path = priv_path.with_suffix(".pub")
priv_path.parent.mkdir(parents=True, exist_ok=True)
if priv_path.exists() and "--force" not in sys.argv:
    sys.exit(f"{priv_path} already exists. Add --force to overwrite.")

key = rsa.generate_private_key(public_exponent=65537, key_size=2048)

# Private key: PKCS#8, encrypted with your passphrase
priv_path.write_bytes(key.private_bytes(
    serialization.Encoding.PEM,
    serialization.PrivateFormat.PKCS8,
    serialization.BestAvailableEncryption(passphrase.encode()),
))

# Public key: PEM file, plus the one-line body Snowflake wants
pub_pem = key.public_key().public_bytes(
    serialization.Encoding.PEM,
    serialization.PublicFormat.SubjectPublicKeyInfo,
).decode()
pub_path.write_text(pub_pem)
body = "".join(l for l in pub_pem.splitlines() if not l.startswith("-----"))

print(f"Private key saved: {priv_path}")
print(f"Public key saved:  {pub_path}")
print("\nCopy this line into the Snowflake script:\n")
print(body)