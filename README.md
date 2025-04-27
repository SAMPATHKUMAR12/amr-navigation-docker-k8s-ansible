# AMR Navigation:

ROS2 packages for ROSbot XL and Nav2 stack


## Prepare environment

1. **Install `ros-dev-tools` and `stm32flash`** (`stm32flash` is not in the ros index and should be installed manually).

    ```bash
    sudo apt-get update
    sudo apt-get install -y ros-dev-tools stm32flash
    ```

2. **Create workspace folder and clone `rosbot_xl_ros` repository.**

    ```bash
    mkdir -p ros2_ws/src
    cd ros2_ws
    git clone https://github.tik.uni-stuttgart.de/ac132944/SampathkumarItagi-ResearchThesis3822.git src/
    ```


## Build and run Gazebo simulation

1. **Build the package**

    ```bash
    export HUSARION_ROS_BUILD=simulation

    source /opt/ros/$ROS_DISTRO/setup.bash

    vcs import src < src/rosbot_xl/rosbot_xl_hardware.repos
    vcs import src < src/rosbot_xl/rosbot_xl_simulation.repos

    rosdep init
    rosdep update --rosdistro $ROS_DISTRO
    rosdep install -i --from-path src --rosdistro $ROS_DISTRO -y
    colcon build
    ```

2. **Running**

    ```bash
    source install/setup.bash
    ros2 launch rosbot_xl_gazebo simulation.launch.py
    ```

## Launching SLAM Toolbox

```bash
    ros2 launch slam_toolbox online_async_launch.py slam_params_file:=./src/slam_toolbox_params.yaml use_sim_time:=true
```

3. **Mapping**

4. **Localization**

5. **Navigation**