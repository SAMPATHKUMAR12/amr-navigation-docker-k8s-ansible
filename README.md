# AMR Navigation:

ROS2 packages for ROSbot XL and Nav2 stack


## Automated SSH Script Based Deployment Approach

1. **Deploy Containers to the AMR** :
   Use the following script to deploy ROS 2 containers to the AMR
   
    ```bash
    xhost +local:docker
    ./ssh_amr_deploy.sh "2,2,1;-2,-2,1;2,-2,1;-2,1,1;0,0,1"
    ```

    
2. **Clean Up Containers on the AMR**:
   This script stops and removes all running ROS 2 containers:

    ```bash
    ./ssh_amr_cleanup.sh
    ```
---



## Manual Build and run Gazebo simulation

1. **Build the package**

    ```bash
    colcon build --symlink-install
    source install/setup.bash
    ```

2. **Running**

    ```bash
    ros2 launch rosbot_xl_gazebo simulation.launch.py lidar_model:=slamtec_lpx_t1
    ```

3. **Launching SLAM Toolbox**

    ```bash
    ros2 launch slam_toolbox online_async_launch.py slam_params_file:=./src/slam_toolbox_params.yaml use_sim_time:=true
    ```

4. **Navigation**
    
    ```bash
    ros2 launch nav2_bringup_custom navigation_launch.py map:=$HOME/ros_ws/my_map.yaml use_sim_time:=true
    ```

5. **RVIZ**
   
    ```bash
    ros2 launch nav2_bringup_custom rviz_launch.py use_sim_time:=true
    ```
