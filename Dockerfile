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




# Step 0: Debug - list all source files containing ros repo (optional)
RUN grep -r 'ros.org' /etc/apt/sources.list /etc/apt/sources.list.d/ || true

# Step 1: Move all ros repo lists away (instead of just one file)
RUN find /etc/apt/sources.list.d/ -type f -exec grep -l 'ros.org' {} \; | xargs -r -I{} mv {} {}.bak || true

# Also check main sources.list
RUN sed -i '/ros.org/d' /etc/apt/sources.list || true

# Step 2: Update package lists & install curl, gnupg (should work now)
RUN apt-get update && apt-get install -y curl gnupg2

# Step 3: Remove expired ROS GPG key
RUN apt-key del F42ED6FBAB17C654 || true

# Step 4: Add new ROS key to keyring
RUN curl -fsSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg

# Step 5: Re-add ROS repo pointing to new keyring
RUN echo "deb [arch=amd64 signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu jammy main" \
    > /etc/apt/sources.list.d/ros2.list

# Step 6: Update again and install other packages
RUN apt-get update && apt-get install -y python3-pip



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

RUN set -eux; \
    # Remove old ROS repo files
    find /etc/apt/sources.list.d/ -type f -name '*ros*' -exec mv {} {}.bak \; || true; \
    sed -i '/ros.org/d' /etc/apt/sources.list || true; \
    # Remove old key (if any)
    apt-key del F42ED6FBAB17C654 || true; \
    rm -f /etc/apt/trusted.gpg.d/ros* || true; \
    # Install curl and gnupg
    apt-get update && apt-get install -y curl gnupg2 lsb-release; \
    # Add new ROS key
    curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key -o /usr/share/keyrings/ros-archive-keyring.gpg; \
    # Add ROS2 repo using new keyring
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(lsb_release -cs) main" > /etc/apt/sources.list.d/ros2.list; \
    apt-get update


RUN apt-get update && \
    apt-get install -y python3-rosdep stm32flash libusb-1.0-0 usbutils screen ros-$ROS_DISTRO-teleop-twist-keyboard python3-pip && \
    pip3 install --no-cache-dir pyftdi && \
    rm -rf /etc/ros/rosdep/sources.list.d/20-default.list && \
    rosdep init && \
    rosdep update --rosdistro $ROS_DISTRO && \
    rosdep install -i --from-path src --rosdistro $ROS_DISTRO -y && \
    apt-get remove -y python3-rosdep python3-pip && \
    apt-get clean && \
    rm -rf src && \
    rm -rf /var/lib/apt/lists/*


RUN apt update && apt install -y ros-humble-nav2-bringup

ENV ROBOT_NAMESPACE=

COPY ./src/slam_toolbox_params.yaml ./slam_toolbox_params.yaml
