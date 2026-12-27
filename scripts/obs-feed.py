"""Publish the signed APK feed to Huawei Cloud OBS, uploading its index last."""

import os
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path


def upload(client, bucket, prefix, directory):
    index = directory / "packages.adb"
    packages = sorted(directory.glob("*.apk"))
    if not packages:
        raise SystemExit("Missing APKs")
    for file in [index, *packages]:
        if file.is_symlink() or not file.is_file() or not file.stat().st_size:
            raise SystemExit(f"Invalid feed file: {file.name}")

    def put(file):
        key = f"{prefix}/{file.name}"
        response = client.putFile(bucket, key, str(file))
        if not 200 <= response.status < 300:
            raise RuntimeError(f"OBS PUT {key}: HTTP {response.status}, "
                               f"{response.errorCode}, request {response.requestId}")

    with ThreadPoolExecutor(max_workers=8) as pool:
        list(pool.map(put, packages))
    # Publish the index only after every package is available.
    put(index)
    print(f"Published {len(packages)} APKs to obs://{bucket}/{prefix}/")


def main():
    import certifi
    from obs import ObsClient

    client = ObsClient(
        access_key_id=os.environ["OBS_AK"],
        secret_access_key=os.environ["OBS_SK"],
        server="https://" + os.environ["OBS_ENDPOINT"],
        ssl_verify=certifi.where(),
        is_signature_negotiation=False,
    )
    try:
        client.context.check_hostname = True
        directory = Path(os.environ.get("OBS_UPLOAD_DIR", "obs-feed"))
        upload(client, os.environ["OBS_BUCKET"], os.environ["OBS_PREFIX"], directory)
    finally:
        client.close()


if __name__ == "__main__":
    main()
