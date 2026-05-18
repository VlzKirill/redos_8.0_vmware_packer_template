#!/usr/bin/bash

# Prepares a Red OS 8.0 guest operating system.

# #### Update the guest operating system. ###
#echo '> Updating the guest operating system indexes, and install necessary packages ...'
#sudo apt-get update
#sudo apt-get install -y net-tools gnupg2 apt-transport-https ca-certificates lsb-release python3 python3-pip perl

#Динамическое изменение hostname
cat << 'EOL' | sudo tee /etc/rc.d/rc.local
#!/bin/bash
if hostname | grep localhost; then
    hostnamectl set-hostname "$(cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w 13 | head -n 1)"
    echo "127.0.0.1 $(hostname)" >> /etc/hosts
fi
test -f /etc/ssh/ssh_host_dsa_key || ssh-keygen -t dsa -f /etc/ssh/ssh_host_dsa_key -N ''
exit 0
EOL

# Делаем скрипит исполняемым
chmod a+x /etc/rc.d/rc.local



### Скрипт очистки. ###
echo '> Creating cleanup script ...'
sudo cat <<EOF > /tmp/cleanup.sh
#!/bin/bash
# Cleans all audit logs.
echo '> Cleaning all audit logs ...'
if [ -f /var/log/audit/audit.log ]; then
    cat /dev/null > /var/log/audit/audit.log
fi
if [ -f /var/log/wtmp ]; then
    cat /dev/null > /var/log/wtmp
fi
if [ -f /var/log/lastlog ]; then
    cat /dev/null > /var/log/lastlog
fi
# Cleans persistent udev rules.
echo '> Cleaning persistent udev rules ...'
if [ -f /etc/udev/rules.d/70-persistent-net.rules ]; then
    rm /etc/udev/rules.d/70-persistent-net.rules
fi
# Cleans /tmp directories.
echo '> Cleaning /tmp directories ...'
rm -rf /tmp/*
rm -rf /var/tmp/*
# Cleans SSH keys.
echo '> Cleaning SSH keys ...'
rm -f /etc/ssh/ssh_host_*
# Sets hostname to localhost.
echo '> Setting hostname to localhost ...'
echo "localhost" > /etc/hostname
hostnamectl set-hostname localhost
# Cleans yum cache.
echo '> Cleaning yum cache ...'
yum clean all
# Cleans the machine-id.
echo '> Cleaning the machine-id ...'
echo "" > /etc/machine-id
# Cleans shell history.
echo '> Cleaning shell history ...'
unset HISTFILE
history -cw
echo > ~/.bash_history
rm -fr /root/.bash_history
EOF

### Делаем исполняемым. ###
echo '> Changeing script permissions for execution ...'
sudo chmod +x /tmp/cleanup.sh

### Запускаем скрипт. ###
echo '> Executing the cleanup script ...'
sudo /tmp/cleanup.sh



## Включаем custom scripts (vmware API для некоторых функций требуется)
echo '> Enable custom scripts ...'
vmware-toolbox-cmd config set deployPkg enable-custom-scripts true

### Готово. ###
echo '> Done.'
echo '> Packer Template Build -- Complete'