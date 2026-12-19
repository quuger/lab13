# ДЗ 13

Yandex Cloud, ru-central1-a, Ubuntu 22.04. Nginx :80 → Gunicorn :8000 → Flask.

Нужны Packer 1.12, Python 3.12, настроенный yc и SSH-ключ ~/.ssh/yc-rsa.

## Сборка

```sh
python3.12 -m venv .venv
source .venv/bin/activate
python -m pip install ansible-core==2.17.14
yc vpc network create hw13-net
yc vpc subnet create hw13-subnet --network-name hw13-net --zone ru-central1-a --range 10.13.0.0/24
export PKR_VAR_subnet=$(yc vpc subnet get hw13-subnet --format json | python -c 'import json,sys; print(json.load(sys.stdin)["id"])')
export PKR_VAR_folder=$(yc config get folder-id)
export YC_TOKEN=$(yc iam create-token)
packer init .
packer validate .
packer build .
```

Образ в Compute Cloud → Образы. ID берётся из manifest.json, поле builds[-1].artifact_id.

## Запуск и проверка

```sh
ansible-playbook -i inventory.ini deploy.yml
yc compute instance restart hw13-web
ip=$(yc compute instance get hw13-web --format json | python -c 'import json,sys; print(json.load(sys.stdin)["network_interfaces"][0]["primary_v4_address"]["one_to_one_nat"]["address"])')
curl -fi --retry 30 --retry-delay 3 --retry-all-errors "http://$ip:80/"
ansible-playbook -i inventory.ini deploy.yml
yc compute instance list
```

## Результат

Образ `fd8sov880lgmq3k72158`, ВМ `fhmvhv5idnp63ecru2gk`. SSH на порту 443.

[Сборка](build.txt) → [запуск](deploy.txt) → [после перезагрузки](reboot.txt) → [повторный запуск](repeat.txt).

После перезагрузки 502 → 200 за 3 с. Повторно changed=0, ВМ одна.
