# AMR Navigation:

ROS2 packages for ROSbot XL and Nav2 stack

## Build and run Gazebo simulation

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
