#!/bin/bash
# Creates two "computers" pc1 and pc2 in GitHub Codespaces. Run: bash setup.sh
set -e

docker build -t lab7 - <<'DOCKERFILE'
FROM rockylinux:9
RUN dnf install -y --allowerasing systemd openssh-server openssh-clients cronie gcc iproute sudo passwd nano procps-ng
RUN systemctl enable sshd crond
CMD ["/usr/sbin/init"]
DOCKERFILE

docker rm -f pc1 pc2 >/dev/null 2>&1 || true
docker network rm labnet >/dev/null 2>&1 || true
docker network create --subnet 172.30.0.0/24 labnet

for n in 1 2; do
  docker run -d --name pc$n --hostname pc$n --network labnet --ip 172.30.0.1$n \
    --privileged --cgroupns=host -v /sys/fs/cgroup:/sys/fs/cgroup:rw \
    --tmpfs /run --tmpfs /tmp lab7
  sleep 5
  docker exec pc$n useradd -m -G wheel,systemd-journal student$n
  docker exec pc$n bash -c "echo student$n:12345 | chpasswd; rm -f /run/nologin"
done

docker cp current_time_79_8.c pc1:/home/student1/
docker exec pc1 chown student1:student1 /home/student1/current_time_79_8.c
echo "Done. PC1: docker exec -it pc1 su - student1"
echo "      PC2: docker exec -it pc2 su - student2"
