#!/bin/bash
# Install Python and necessary packages
sudo yum update -y
sudo yum install -y python3 python3-pip git

# Clone the repository (replace with your actual repo/branch)
git clone https://github.com/your-username/your-repo.git /home/ec2-user/app
cd /home/ec2-user/app

# Install API dependencies (assuming requirements.txt exists)
sudo pip3 install -r requirements.txt

# Create a systemd service file for the API
cat > /etc/systemd/system/api.service <<- EOF
[Unit]
Description=Simple REST API Server
After=network.target

[Service]
User=ec2-user
WorkingDirectory=/home/ec2-user/app
ExecStart=/usr/bin/python3 app.py 
Restart=always
Environment=PORT=${api_port}

[Install]
WantedBy=multi-user.target
EOF

# Reload the systemd manager configuration
sudo systemctl daemon-reload

# Enable and start the service
sudo systemctl enable api.service
sudo systemctl start api.service
