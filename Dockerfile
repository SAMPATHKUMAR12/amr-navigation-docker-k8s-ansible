ARG ROS_DISTRO=humble
ARG PREFIX=

FROM husarnet/ros:${PREFIX}${ROS_DISTRO}-ros-core

ARG PREFIX

# Select bash as default shell
SHELL ["/bin/bash", "-c"]

ENV IGNITION_VERSION=fortress
ENV HUSARION_ROS_BUILD=simulation

WORKDIR /ros2_ws

# Copy local ROSbot XL source files
COPY ./src/ ./src/

RUN rm -rf ./src/build ./src/install ./src/log


# Install everything needed
RUN MYDISTRO=${PREFIX:-ros}; MYDISTRO=${MYDISTRO//-/} && \
    apt-get update --fix-missing && apt-get install -y \
        python3-pip \
        python3-colcon-common-extensions \
        python3-rosdep \
        python3-vcstool \
        ros-$ROS_DISTRO-teleop-twist-keyboard \
        git && \
    apt-get upgrade -y && \
    # Build & install ROSbot XL packages
    source "/opt/$MYDISTRO/$ROS_DISTRO/setup.bash" && \
    #git clone https://github.com/husarion/rosbot_xl_ros.git /ros2_ws/src && \
    #vcs import src < src/rosbot_xl/rosbot_xl_hardware.repos && \
    #vcs import src < src/rosbot_xl/rosbot_xl_simulation.repos && \
    # Fix for rosdep on Vulcanexus base image
    rm -rf /etc/ros/rosdep/sources.list.d/20-default.list && \
    rosdep init && \
    rosdep update --rosdistro $ROS_DISTRO && \
    rosdep install -i --from-path src --rosdistro $ROS_DISTRO -y && \
    # Build
    colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release && \
    # Save version
    echo $(cat /ros2_ws/src/rosbot_xl_gazebo/package.xml | grep '<version>' | sed -r 's/.*<version>([0-9]+.[0-9]+.[0-9]+)<\/version>/\1/g') > /version.txt && \
    # Optimize size
    rm -rf build log src && \
    export SUDO_FORCE_REMOVE=yes && \
    apt-get remove -y \
        python3-pip \
        python3-colcon-common-extensions \
        python3-rosdep \
        python3-vcstool \
        git && \
    apt-get autoremove -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*


RUN apt-get update && \
    apt-get install -y ros-humble-nav2-bringup


COPY ./src/slam_toolbox_params.yaml ./slam_toolbox_params.yaml
