FROM ubuntu:22.04

# Evitar prompts interactivos
ENV DEBIAN_FRONTEND=noninteractive

# Instalar paquetes, crear /run/sshd inmediatamente después, y limpiar
RUN apt-get update && \
    apt-get install -y openssh-server sudo && \
    mkdir -p /run/sshd && \
    chmod 755 /run/sshd && \
    ssh-keygen -A && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Crear usuario ansible
RUN useradd -m -s /bin/bash ansible && \
    echo 'ansible:ansible' | chpasswd && \
    usermod -aG sudo ansible && \
    echo 'ansible ALL=(ALL) NOPASSWD:ALL' >> /etc/sudoers

# Configurar SSH para permitir passwords
RUN sed -i 's/#PermitRootLogin prohibit-password/PermitRootLogin yes/' /etc/ssh/sshd_config && \
    sed -i 's/#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config

# Exponer puerto
EXPOSE 22

# Comando para correr SSH
CMD ["/usr/sbin/sshd", "-D"]