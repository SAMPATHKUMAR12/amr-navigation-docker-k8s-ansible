ARG ROS_DISTRO=humble
ARG PREFIX=

FROM husarnet/ros:${PREFIX}${ROS_DISTRO}-ros-base AS ros_builder

ARG ROS_DISTRO
ARG PREFIX

SHELL ["/bin/bash", "-c"]

WORKDIR /ros2_ws


# Copy local ROSbot XL source files
COPY ./src/ ./src/

RUN rm -rf ./src/build ./src/install ./src/log

RUN apt-get update && apt-get install -y \
        python3-pip

RUN rm -rf /etc/ros/rosdep/sources.list.d/20-default.list && \
    rosdep init && \
    rosdep update --rosdistro $ROS_DISTRO && \
    rosdep install --from-paths src --ignore-src -y && \
    MYDISTRO=${PREFIX:-ros}; MYDISTRO=${MYDISTRO//-/} && \
    source /opt/$MYDISTRO/$ROS_DISTRO/setup.bash && \
    colcon build --cmake-args -DCMAKE_BUILD_TYPE=Release  && \
    echo $(cat /ros2_ws/src/rosbot_xl/package.xml | grep '<version>' | sed -r 's/.*<version>([0-9]+.[0-9]+.[0-9]+)<\/version>/\1/g') >> /version.txt && \
    rm -rf build log


## =========================== Final Stage ===============================
FROM husarnet/ros:${PREFIX}${ROS_DISTRO}-ros-core

ARG ROS_DISTRO
ARG PREFIX

SHELL ["/bin/bash", "-c"]

WORKDIR /ros2_ws

COPY --from=ros_builder /ros2_ws /ros2_ws
COPY --from=ros_builder /version.txt /version.txt

# for backward compatibility
RUN chmod +x src/rosbot_xl_utils/rosbot_xl_utils/flash-firmware.py && \
    cp src/rosbot_xl_utils/rosbot_xl_utils/flash-firmware.py /usr/bin/ && \
    cp src/rosbot_xl_utils/rosbot_xl_utils/flash-firmware.py / && \
    cp install/rosbot_xl_utils/share/rosbot_xl_utils/firmware/firmware-*.bin /root/firmware.bin && \
    cp install/rosbot_xl_utils/share/rosbot_xl_utils/firmware/firmware-*.bin /firmware.bin
    
RUN apt-get update && apt-get install -y \
        python3-pip \
        python3-rosdep \
        stm32flash \
        libusb-1.0 \
        usbutils \
        screen \
        ros-$ROS_DISTRO-teleop-twist-keyboard && \
    pip3 install pyftdi && \
    rm -rf /etc/ros/rosdep/sources.list.d/20-default.list && \
    rosdep init && \
    rosdep update --rosdistro $ROS_DISTRO && \
    rosdep install -i --from-path src --rosdistro $ROS_DISTRO -y && \
    # Size optimalization
    apt-get remove -y \
        python3-rosdep \
        python3-pip && \
    apt-get clean && \
    rm -rf src && \
    rm -rf /var/lib/apt/lists/*

RUN apt update && apt install -y ros-humble-nav2-bringup

ENV ROBOT_NAMESPACE=


