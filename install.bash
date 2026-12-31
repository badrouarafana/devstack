sudo useradd -s /bin/bash -d /opt/stack -m stack
sudo chmod +x /opt/stack
echo "stack ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/stack
sudo -u stack -i
git clone https://opendev.org/openstack/devstack
cd devstack
cat > local.conf <<'EOF'
#
# DevStack local.conf
# OpenStack 2026.2 (stable branch)
# Ubuntu 24.04 (Noble)
# Neutron ML2 + Open vSwitch
# Floating IP Port Forwarding enabled
#

[[local|localrc]]

# --------------------------------------------------
# Credentials
# --------------------------------------------------

DATABASE_PASSWORD=password
RABBIT_PASSWORD=password
SERVICE_PASSWORD=password
SERVICE_TOKEN=password
ADMIN_PASSWORD=password

# --------------------------------------------------
# Host configuration
# --------------------------------------------------

HOST_IP=192.168.1.47

# --------------------------------------------------
# OpenStack stable branch
# --------------------------------------------------

TARGET_BRANCH=stable/2026.2
REQUIREMENTS_BRANCH=stable/2026.2
RECLONE=yes

# --------------------------------------------------
# Horizon dashboard
# --------------------------------------------------

enable_service horizon

# --------------------------------------------------
# Disable unused services
# --------------------------------------------------

disable_service cinder c-sch c-api c-vol
disable_service tempest
disable_service swift

# --------------------------------------------------
# Disable OVN
# Use Open vSwitch instead
# --------------------------------------------------

disable_service ovn
disable_service ovn-controller
disable_service ovn-northd
disable_service q-ovn-agent

# --------------------------------------------------
# Neutron ML2 + Open vSwitch
# --------------------------------------------------

Q_AGENT=openvswitch

enable_service q-svc
enable_service q-agt
enable_service q-dhcp
enable_service q-l3
enable_service q-meta

# --------------------------------------------------
# Neutron server configuration
# --------------------------------------------------

[[post-config|$NEUTRON_CONF]]

[DEFAULT]
debug = True
verbose = True
service_plugins = router,port_forwarding

# --------------------------------------------------
# Neutron L3 Agent configuration
# --------------------------------------------------

[[post-config|$Q_L3_CONF_FILE]]

[agent]
extensions = port_forwarding

# --------------------------------------------------
# Neutron ML2 configuration
# --------------------------------------------------

[[post-config|/$Q_PLUGIN_CONF_FILE]]

[ml2]
type_drivers = flat,gre,vlan,vxlan
project_network_types = vxlan
mechanism_drivers = openvswitch,l2population

[agent]
tunnel_types = vxlan,gre

# --------------------------------------------------
# Optional network ranges
# Uncomment if needed
# --------------------------------------------------

#[ml2_type_vxlan]
#vni_ranges = 1:10000

#[ml2_type_flat]
#flat_networks = *

#[ml2_type_gre]
#tunnel_id_ranges = 1:10000

#[ml2_type_vlan]
#network_vlan_ranges = project:1:1000
EOF

