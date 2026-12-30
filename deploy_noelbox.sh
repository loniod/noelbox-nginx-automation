#!/bin/bash
# This script installs and configures the live service status monitoring tool.
PACKAGE_NAME="nginx"
SERVICE_NAME="nginx"
DIR_PATH='/var/www/noelbox-christmas-app'
PROJECT_PATH='/home/ubuntu/workspace/noel-christmas-app'
ARTIFACT_NAME='noelbox-christmas-app'
COMPANY_NAME='noelbox'
#1 Install the package if it is not already installed
echo "==============================================================="
echo "Checking if $PACKAGE_NAME is installed..."
echo "==============================================================="
if ! dpkg -l | grep -q "$PACKAGE_NAME"; then
    echo "Installing $PACKAGE_NAME..."
    sudo apt-get update -y
    sudo apt-get install -y "$PACKAGE_NAME"
else
    echo "$PACKAGE_NAME is already installed."
fi
#2 Configure the service to start on boot
echo "==============================================================="
echo "Configuring $SERVICE_NAME to start on boot..."
echo "==============================================================="
sudo systemctl start "$SERVICE_NAME" 2>/dev/null || echo "Failed to start $SERVICE_NAME"
sudo systemctl enable "$SERVICE_NAME"
sudo systemctl status "$SERVICE_NAME" 2>/dev/null || echo "Failed to get status of $SERVICE_NAME"
#4 Check linux system & service status using Exit code
echo "==============================================================="
echo "Checking $COMPANY_NAME system & Service status..."
echo "==============================================================="

read -p "Enter a linux service name to check its status: " SERVICE_NAME

systemctl is-active --quiet "$SERVICE_NAME"
STATUS_CODE=$?

if [ $STATUS_CODE -eq 0 ]; then
    echo "$SERVICE_NAME is Active and running. (Exit code: $STATUS_CODE)"   
else
    echo "ALERT $SERVICE_NAME is STOPPED and not running. (Exit code: $STATUS_CODE)"
fi
echo "==============================================================="
echo "system uptime: $(uptime -p) "
echo "==============================================================="
#3 Create a directory for the project if it doesn't exist
echo "==============================================================="
echo "Creating directory $DIR_PATH if it doesn't exist..."
echo "==============================================================="
if [ ! -d "$DIR_PATH" ]; then
    sudo mkdir -p "$DIR_PATH"
    echo "Directory $DIR_PATH created."
else
    echo "Directory $DIR_PATH already exists."
fi
#5 Copy the project files to the directory
echo "==============================================================="
echo "Copying project files from $PROJECT_PATH to $DIR_PATH..."
echo "==============================================================="
if [ -d "$PROJECT_PATH" ]; then
    sudo cp -r "$PROJECT_PATH"/* "$DIR_PATH"
    echo "Project files copied to $DIR_PATH."
else
    echo "Project path $PROJECT_PATH does not exist. Please check the path."
fi
#6 Bounce the service to apply changes
echo "==============================================================="
echo "Restarting $SERVICE_NAME to apply changes..."
echo "==============================================================="
sudo systemctl restart "$SERVICE_NAME"  
echo "$SERVICE_NAME restarted successfully."
#7 Display the status of the service after restart
echo "==============================================================="
echo "Checking $SERVICE_NAME status after restart..."
echo "==============================================================="
systemctl is-active --quiet "$SERVICE_NAME"
STATUS_CODE=$?
if [ $STATUS_CODE -eq 0 ]; then
    echo "$SERVICE_NAME is Active and running after restart. (Exit code: $STATUS_CODE)"   
else
    echo "ALERT $SERVICE_NAME is STOPPED and not running after restart. (Exit code: $STATUS_CODE)"
fi          


