FROM alpine:3.20

RUN apk add --no-cache samba shadow \
    && mkdir -p /run/samba /share \
    && adduser -D -H -s /sbin/nologin guestuser \
    && chown -R guestuser:guestuser /share \
    && chmod -R 0775 /share

RUN smbd smbcontrol smbd debug 3

RUN cat > /etc/samba/smb.conf <<'EOF'
[global]
   workgroup = WORKGROUP
   server string = Samba Guest Server
   security = user
   map to guest = Bad User
   guest account = guestuser
   log file = /dev/stdout
   max log size = 0
   server min protocol = SMB2
   client min protocol = SMB2
   
   # Ottimizzazioni Apple iOS/macOS
   vfs objects = fruit streams_xattr
   fruit:metadata = stream
   fruit:model = MacSamba

[guest]
   path = /share
   browseable = yes
   guest ok = yes
   writable = yes
   read only = no
   force user = guestuser
   force group = guestuser
   create mask = 0777
   directory mask = 0777
   force create mode = 0777
   force directory mode = 0777
EOF

VOLUME /share

# anche se monti una cartella esterna dal tuo PC.
EXPOSE 139/tcp 445/tcp

CMD ["sh", "-c", "chmod 777 /share && chown -R guestuser:guestuser /share && exec smbd -F --no-process-group"]