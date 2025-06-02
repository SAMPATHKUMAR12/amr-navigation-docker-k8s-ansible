# Rosbot-XL: AMR Navigation:
---


## SSH Script Based Deployment Approach

1. **Deployment script** :
   Deploys ROS2 containers to the AMR
   
    ```bash
    ./ssh_script_amr_deploy.sh
    ```

   Run RVIZ on the robot directly using remote desktop server access
   
    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py                 
    ```
3. **Cleanup script**:
   Removes running ROS2 containers on the AMR

    ```bash
    ./ssh_script_amr_cleanup.sh
    ```
---

## Ansible Script Based Deployment Approach

1. **Deployment script**
   
   Deploys ROS2 containers to the AMR
   
    ```bash
    ansible-playbook -i hosts.ini ansible_amr_deploy.yml
    ```

   Run RVIZ on the robot directly using remote desktop server access

    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py                
    ```

3. **Cleanup script**:
   
   Removes running ROS2 containers on the AMR
   
    ```bash
    ansible-playbook -i hosts.ini ansible_amr_cleanup.yml
    ```
---


## Manual Build And Run Directly on Rosbot XL Robot

1. **Build the package**

    ```bash
    colcon build --symlink-install
    source install/setup.bash
    ```

2. **Running**

    ```bash
    ros2 launch rosbot_xl_bringup bringup.launch.py
    ```


3. **Start Lidar**

    ```bash
    ros2 launch sllidar_ros2 view_sllidar_t1_launch.py
    ```

4. **Launching SLAM Toolbox**

    ```bash
    ros2 launch slam_toolbox online_sync_launch.py slam_params_file:=./src/slam_toolbox_params.yaml
    ```

5. **Navigation**
    
    ```bash
    ros2 launch nav2_bringup_custom navigation_launch.py map:=$HOME/ros_ws/my_map.yaml
    ```

6. **RVIZ**
   
    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py
    ```
