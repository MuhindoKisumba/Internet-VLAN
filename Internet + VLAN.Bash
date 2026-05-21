############################################################
# CONFIGURATION FORTIGATE : INTERNET + VLAN ENTREPRISE
############################################################

############################
# 1. CONFIGURATION SYSTEME
############################
config system global
    set hostname FGT-VLAN
    set timezone 28
end

############################
# 2. INTERFACE WAN (INTERNET)
############################
config system interface
    edit "wan1"
        set ip 192.168.1.2 255.255.255.0
        set allowaccess ping https ssh
        set role wan
    next
end

############################
# 3. ROUTE PAR DEFAUT
############################
config router static
    edit 1
        set gateway 192.168.1.1
        set device "wan1"
    next
end

############################
# 4. DNS
############################
config system dns
    set primary 8.8.8.8
    set secondary 1.1.1.1
end

############################
# 5. INTERFACE LAN PARENT
############################
config system interface
    edit "lan"
        set ip 10.0.0.1 255.255.255.0
        set allowaccess ping https ssh
        set role lan
    next
end

############################################################
# 6. VLAN ADMIN
############################################################
config system interface
    edit "VLAN_ADMIN"
        set vdom root
        set interface "lan"
        set vlanid 10
        set ip 10.10.10.1 255.255.255.0
        set allowaccess ping
    next
end

############################################################
# 7. VLAN STAFF
############################################################
config system interface
    edit "VLAN_STAFF"
        set vdom root
        set interface "lan"
        set vlanid 20
        set ip 10.20.20.1 255.255.255.0
        set allowaccess ping
    next
end

############################################################
# 8. VLAN GUEST
############################################################
config system interface
    edit "VLAN_GUEST"
        set vdom root
        set interface "lan"
        set vlanid 30
        set ip 10.30.30.1 255.255.255.0
        set allowaccess ping
    next
end

############################################################
# 9. DHCP VLAN ADMIN
############################################################
config system dhcp server
    edit 10
        set interface "VLAN_ADMIN"
        set default-gateway 10.10.10.1
        set netmask 255.255.255.0

        config ip-range
            edit 1
                set start-ip 10.10.10.50
                set end-ip 10.10.10.200
            next
        end

        set dns-service default
    next
end

############################################################
# 10. DHCP VLAN STAFF
############################################################
config system dhcp server
    edit 20
        set interface "VLAN_STAFF"
        set default-gateway 10.20.20.1
        set netmask 255.255.255.0

        config ip-range
            edit 1
                set start-ip 10.20.20.50
                set end-ip 10.20.20.200
            next
        end

        set dns-service default
    next
end

############################################################
# 11. DHCP VLAN GUEST
############################################################
config system dhcp server
    edit 30
        set interface "VLAN_GUEST"
        set default-gateway 10.30.30.1
        set netmask 255.255.255.0

        config ip-range
            edit 1
                set start-ip 10.30.30.50
                set end-ip 10.30.30.200
            next
        end

        set dns-service default
    next
end

############################################################
# 12. OBJETS FIREWALL
############################################################
config firewall address
    edit "NET_ADMIN"
        set subnet 10.10.10.0 255.255.255.0
    next

    edit "NET_STAFF"
        set subnet 10.20.20.0 255.255.255.0
    next

    edit "NET_GUEST"
        set subnet 10.30.30.0 255.255.255.0
    next
end

############################################################
# 13. POLITIQUE ADMIN -> INTERNET
############################################################
config firewall policy
    edit 1
        set name "ADMIN_TO_INTERNET"
        set srcintf "VLAN_ADMIN"
        set dstintf "wan1"
        set srcaddr "NET_ADMIN"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set nat enable
        set utm-status enable
        set av-profile "default"
        set ips-sensor "default"
        set webfilter-profile "default"
        set logtraffic all
    next
end

############################################################
# 14. POLITIQUE STAFF -> INTERNET
############################################################
config firewall policy
    edit 2
        set name "STAFF_TO_INTERNET"
        set srcintf "VLAN_STAFF"
        set dstintf "wan1"
        set srcaddr "NET_STAFF"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "ALL"
        set nat enable
        set utm-status enable
        set av-profile "default"
        set ips-sensor "default"
        set webfilter-profile "default"
        set logtraffic all
    next
end

############################################################
# 15. POLITIQUE GUEST -> INTERNET
############################################################
config firewall policy
    edit 3
        set name "GUEST_TO_INTERNET"
        set srcintf "VLAN_GUEST"
        set dstintf "wan1"
        set srcaddr "NET_GUEST"
        set dstaddr "all"
        set action accept
        set schedule "always"
        set service "HTTP" "HTTPS" "DNS"
        set nat enable
        set logtraffic all
    next
end

############################################################
# 16. BLOQUER GUEST -> LAN INTERNE
############################################################
config firewall policy
    edit 4
        set name "BLOCK_GUEST_INTERNAL"
        set srcintf "VLAN_GUEST"
        set dstintf "VLAN_ADMIN"
        set srcaddr "NET_GUEST"
        set dstaddr "NET_ADMIN"
        set action deny
        set schedule "always"
        set service "ALL"
        set logtraffic all
    next
end

config firewall policy
    edit 5
        set name "BLOCK_GUEST_STAFF"
        set srcintf "VLAN_GUEST"
        set dstintf "VLAN_STAFF"
        set srcaddr "NET_GUEST"
        set dstaddr "NET_STAFF"
        set action deny
        set schedule "always"
        set service "ALL"
        set logtraffic all
    next
end

############################################################
# 17. LOGS
############################################################
config log setting
    set status enable
end

############################################################
# 18. COMMANDES DE VERIFICATION
############################################################

# Etat système
get system status

# Interfaces
show system interface

# DHCP
show system dhcp server

# Routage
get router info routing-table all

# Politiques
show firewall policy

# Sessions
diagnose sys session list

# Performance
get system performance status

