# Rosbot-XL: Autonomous Mobile Robot (AMR) Navigation


## SSH Script Based Deployment Approach

1. **Deploy Containers to the AMR** :
   Use the following script to deploy ROS 2 containers to the AMR
   
    ```bash
    ./ssh_amr_deploy.sh "2,2,1;-2,-2,1;2,-2,1;-2,1,1;0,0,1"
    ```

   Launch RVIZ (via Remote Desktop) to visualize and interact with the robot’s environment
   
    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py                 
    ```
    
2. **Clean Up Containers on the AMR**:
   This script stops and removes all running ROS 2 containers:

    ```bash
    ./ssh_script_amr_cleanup.sh
    ```
---

## Ansible Script Based Deployment Approach

1. **Deployment script**
   
   Use this command to deploy ROS 2 containers to the AMR using Ansible:
   
    ```bash
    ansible-playbook -i hosts.ini ansible_amr_deploy.yml --extra-vars "goals='2,1,1;1,1,1'"
    ```

   Launch RVIZ (via Remote Desktop) to visualize and interact with the robot’s environment

    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py                
    ```

2. **Clean Up Containers on the AMR**:
   
   This script stops and removes all running ROS 2 containers:
   
    ```bash
    ansible-playbook -i hosts.ini ansible_amr_cleanup.yml
    ```
---

## Kubernetes Based Deployment Approach

1. **Deployment script**
   
   Use this command to deploy ROS 2 pods to the AMR:
   
    ```bash
    ./k8s_deploy.sh
    ```

   Launch RVIZ (via Remote Desktop) to visualize and interact with the robot’s environment

    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py                
    ```

2. **Clean Up Containers on the AMR**:
   
   This script stops and removes all running ROS 2 pods:
   
    ```bash
    ./k8s_cleanup.sh
    ```
---

## Manual Build and Execution on Rosbot-XL

1. **Build the ROS 2 Workspace**:
    Compile the workspace on the robot

    ```bash
    colcon build --symlink-install
    source install/setup.bash
    ```

2. **Start the Robot Bringup**:
    Launch the main bringup file to initialize the robot

    ```bash
    ros2 launch rosbot_xl_bringup bringup.launch.py
    ```


3. **Start the LiDAR Driver**:
    Launch the SLLiDAR sensor

    ```bash
    ros2 launch sllidar_ros2 view_sllidar_t1_launch.py
    ```

4. **Run SLAM Toolbox**:
    Launch online SLAM for real-time mapping

    ```bash
    ros2 launch slam_toolbox online_sync_launch.py slam_params_file:=./src/slam_toolbox_params.yaml
    ```

5. **Start the Navigation Stack**:
    Begin autonomous navigation

    ```bash
    ros2 launch nav2_bringup_custom navigation_launch.py map:=$HOME/ros_ws/my_map.yaml
    ```

6. **Visualize with RVIZ**:
   Open RVIZ for monitoring and control

    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py
    ```
