#!/bin/bash

function wait () {
  echo "Did you do the README and the forensic question? (y/n)"
  read -r user_input
  if [ "$user_input" == 'y' ]
  then
    echo "continuing..."
  else
		echo -e "\e[1;42m Exiting... \e[0m"
		exit 0
  fi
	echo "should we continue? (y|n)"
	read -r user_input
	if [ "$user_input" == 'y' ]
	then
		echo "continuing..."
	else
		echo -e "\e[1;42m Exiting... \e[0m"
		exit 0
	fi
}
function should () {
	echo "should I \"$1\" (y|n|e)"
	read -r user_input
	if [ "$user_input" == 'y' ]
	then
		$1
		status
	elif [ "$user_input" == 'n' ]
	then
		echo -e "\e[1;43m Skipping... \e[0m"
	else
		echo -e "\e[1;42m Exiting... \e[0m"
		exit 0
	fi
}
function status () {
	if [ "$?" = '0' ]
	then
		echo -e "\e[1;42m Success \e[0m"
	else
		echo -e "\e[1;41m Failure \e[0m"
	fi
}
function check_dir () {
	if [ -d "$1" ]
	then
		echo "$2"
		wait
	else
		echo "dir $2 not found"
	fi
}
# Function to source all files from the functions folder
source_files() {
  # Get the directory path of the script
  script_dir=$(dirname "$0")
  folder_path="$script_dir/functions"

  # Iterate over files in the folder
  for file in "$folder_path"/*.sh; do
    if [[ -f "$file" ]]; then
      source "$file"
    fi
  done
}

if [ "$EUID" -ne 0 ]
	then echo "Please run as root"
	exit
fi

function lightdm () {
	echo "installing lightdm"
	apt update apt install lightdm lightdm-gtk-greeter -y
	systemctl enable lightdm
	echo "done..."
}

function ufw () {
	echo "installing and updating firewall"
	apt update
	apt install -y ufw
	ufw allow ssh
	ufw default deny incoming
	ufw default allow outgoing
	ufw --force enable
	ufw status verbose
	echo "done..."
}

function findingBackdoors() {
    echo "Finding backdoors"
    apt install nmap -y
    nmap -sV -f -p- 127.0.0.1
    netstat -tulpn
    echo "At this time research suspicious port numbers, some userful commands are:
    ps -aux | grep [process id] ::::::::: finds which file started a process
    "
    pause
    apt purge nmap -y
    echo "done"
}

function backup() {
   if !(test -f nondefaultfiles); then
        echo "Making backups of essential files"
        cp /etc/passwd passwd
        cp /etc/shadow shadow
        cp /etc/group group
        cp /etc/gshadow gshadow
        cp /etc/sudoers sudoers
        pause

        dpkg-query -W -f='${Conffiles}\n' '*' | awk 'OFS="  "{print $2,$1}' | md5sum -c 2>/dev/null | awk -F': ' '$2 !~ /OK/{print $1}' > nondefaultfiles
        cat nondefaultfiles
        echo "This is a list all of the configuration files that have been changed by the cyberpatriot folks, these should be investigated, this list has been saved to $(pwd)/nondefaultfiles for your future reference"
        pause
    else
        echo "Script has already been run, skipping backups..."
        pause
    fi
}

function unauthorizedFiles() {
    echo "Removing unauthorized files"
    ls -alR /home/*/*
    echo "Above is a list of all files in the home directory"
    echo "Remove all unauthorized files and investigate files with strange ownership or permissions"
    pause
	echo "done..."
}

function securityPackages() {
    echo "Installing PAM packages"
    apt install libpam-cracklib -y
    apt install libpam-tmpdin -y
    apt install libpam-usb -y
    echo "done"
}

function pamConfiguration() {
    echo "Configuring PAM"
    echo "
    auth	required	pam_cracklib.so reject_username enforce_for_root maxclassrepeat=5 maxsequence=5 dcredit=-1 ocredit=-1 lcredit=-1 ucredit=-1 minlen=16 difok=5 retry=3
    auth	required	pam_unix.so sha512 use_authtok remember=5
    "
    editfile /etc/pam.d/common-password
	echo "done..."
}

function passwordExpiration() {
    echo "Configuring password expiration"
    useradd --defaults --inactive 30 --expiredate 90 --shell /bin/bash
    echo "
    PASS_MAX_DAYS 90
    PASS_MIN_DAYS 30
    PASS_WARN_AGE 7
    umask 027
    "
    editfile /etc/login.defs
	echo "done"
}

function auditPolicy() {
    echo "installing audit packages"
    apt install auditd -y
    systemctl enable auditd
    echo "Enable Audit at startup"
    echo "
    add => GRUB_CMDLINE_LINUX=\"audit=1\"
    "
    editfile /etc/default/grub
    update-grub
    echo "Setting Auditing settings"
    echo "
    max_log_file = 6
    space_left_action = email
    action_mail_acct = root
    admin_space_left_action = halt
    max_log_file_action = keep_logs
    "
    editfile /etc/audit/auditd.conf

    if [ $systembit -eq 32 ]
    then
        echo "
    -a always,exit -F arch=b32-S adjtimex -S settimeofday -S stime -k time-change
    -a always,exit -F arch=b32 -S clock_settime -k time-change
    -w /etc/localtime -p wa -k time-change

    -a always,exit -F arch=b32 -S sethostname -S setdomainname -k system-locale
    -w /etc/issue -p wa -k system-locale
    -w /etc/issue.net -p wa -k system-locale
    -w /etc/hosts -p wa -k system-locale
    -w /etc/sysconfig/network -p wa -k system-locale

    -a always,exit -F arch=b32 -S chmod -S fchmod -S fchmodat -F auid>=1000 -F auid!=4294967295 -k perm_mod
    -a always,exit -F arch=b32 -S chown -S fchown -S fchownat -S lchown -F auid>=1000 -F auid!=4294967295 -k perm_mod
    -a always,exit -F arch=b32 -S setxattr-S lsetxattr -S fsetxattr -S removexattr -S lremovexattr -S fremovexattr -F auid>=1000 -F auid!=4294967295 -k perm_mod

    -a always,exit -F arch=b32 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k access
    -a always,exit -F arch=b32 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k access

    -a always,exit -F arch=b32 -S mount -F auid>=1000 -F auid!=4294967295 -k mounts

    -a always,exit -F arch=b32 -S unlink -S unlinkat -S rename -S renameat -F auid>=1000 -F auid!=4294967295 -k delete

    -w /sbin/insmod -p x -k modules
    -w /sbin/rmmod -p x -k modules
    -w /sbin/modprobe -p x -k modules
    -a always,exit -F arch=b32 -S init_module -S delete_module -k modules
    "
    else
        echo "
    -a always,exit -F arch=b64 -S adjtimex -S settimeofday -k time-change
    -a always,exit -F arch=b32 -S adjtimex -S settimeofday -S stime -k time-change
    -a always,exit -F arch=b64 -S clock_settime -k time-change
    -a always,exit -F arch=b32 -S clock_settime -k time-change
    -w /etc/localtime -p wa -k time-change

    -a always,exit -F arch=b64 -S sethostname -S setdomainname -k system-locale
    -a always,exit -F arch=b32 -S sethostname -S setdomainname -k system-locale
    -w /etc/issue -p wa -k system-locale
    -w /etc/issue.net -p wa -k system-locale
    -w /etc/hosts -p wa -k system-locale
    -w /etc/sysconfig/network -p wa -k system-locale

    -a always,exit -F arch=b64 -S chmod -S fchmod -S fchmodat -F auid>=1000 -F auid!=4294967295 -k perm_mod
    -a always,exit -F arch=b32 -S chmod -S fchmod -S fchmodat -F auid>=1000 -F auid!=4294967295 -k perm_mod
    -a always,exit -F arch=b64 -S chown -S fchown -S fchownat -S lchown -F auid>=1000 -F auid!=4294967295 -k perm_mod
    -a always,exit -F arch=b32 -S chown -S fchown -S fchownat -S lchown -F auid>=1000 -F auid!=4294967295 -k perm_mod
    -a always,exit -F arch=b64 -S setxattr -S lsetxattr -S fsetxattr -S removexattr -S lremovexattr -S fremovexattr -F auid>=1000 -F auid!=4294967295 -k perm_mod
    -a always,exit -F arch=b32 -S setxattr -S lsetxattr -S fsetxattr -S removexattr -S lremovexattr -S fremovexattr -F auid>=1000 -F auid!=4294967295 -k perm_mod

    -a always,exit -F arch=b64 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k access
    -a always,exit -F arch=b32 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EACCES -F auid>=1000 -F auid!=4294967295 -k access
    -a always,exit -F arch=b64 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k access
    -a always,exit -F arch=b32 -S creat -S open -S openat -S truncate -S ftruncate -F exit=-EPERM -F auid>=1000 -F auid!=4294967295 -k access

    -a always,exit -F arch=b64 -S mount -F auid>=1000 -F auid!=4294967295 -k mounts
    -a always,exit -F arch=b32 -S mount -F auid>=1000 -F auid!=4294967295 -k mounts

    -a always,exit -F arch=b64 -S unlink -S unlinkat -S rename -S renameat -F auid>=1000 -F auid!=4294967295 -k delete
    -a always,exit -F arch=b32 -S unlink -S unlinkat -S rename -S renameat -F auid>=1000 -F auid!=4294967295 -k delete

    -w /sbin/insmod -p x -k modules
    -w /sbin/rmmod -p x -k modules
    -w /sbin/modprobe -p x -k modules
    -a always,exit -F arch=b64 -S init_module -S delete_module -k modules
    "
    fi
    echo "-w /sbin/insmod -p x -k modules
    -w /sbin/rmmod -p x -k modules
    -w /sbin/modprobe -p x -k modules
    -a always,exit -F arch=b64 -S init_module -S delete_module -k modules

    -w /etc/apparmor/ -pwa -k MAC-policy
    -w /etc/apparmor.d/ -p wa -k MAC-policy

    -w /var/log/faillog -p wa -k logins
    -w /var/log/lastlog -p wa -k logins
    -w /var/log/tallylog -p wa -k logins

    -w /var/run/utmp -p wa -k session
    -w /var/log/wtmp -p wa -k logins
    -w /var/log/btmp -p wa -k logins

    -w /etc/sudoers -p wa -k scope
    -w /etc/sudoers.d/ -p wa -k scope

    -w /var/log/sudo.log -p wa -k actions

    -e 2
    "
    editfile /etc/audit/audit.rules
    service auditd restart
    echo "done..."
}

function end () {
	echo "
REBOOT IMMEDIATELY FOR EVERYTHING TO TAKE EFFECT
source_files
should install_dependencies
should update_and_upgrade
should edit_lightdm
should enable_ufw_firewall
should enable_clamtk
should search_for_prohibited_files
should change_passwords"
	echo "The script is over; please type (y) to exit"
	read -r user_input
	if [ "$user_input" == 'y' ]
		exit
	else 
		exit
}

awk -F: '$3 >= 1000 && $3 != 65534 {print $1}' /etc/passwd | while read user; do
    if groups "$user" | grep -qw "sudo"; then
        echo "$user : Admin"
    else
        echo "$user : Standard User"
    fi
done
