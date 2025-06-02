#!/usr/bin/env python3
"""
Launch just the SLLIDAR driver – no GUI, no Rviz.
"""

from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node


def generate_launch_description():
    # ---- User-tunable launch arguments --------------------------------------
    channel_type     = LaunchConfiguration('channel_type',     default='udp')
    udp_ip           = LaunchConfiguration('udp_ip',           default='192.168.11.2')
    udp_port         = LaunchConfiguration('udp_port',         default='8089')
    frame_id         = LaunchConfiguration('frame_id',         default='laser')
    inverted         = LaunchConfiguration('inverted',         default='false')
    angle_compensate = LaunchConfiguration('angle_compensate', default='true')
    scan_mode        = LaunchConfiguration('scan_mode',        default='Sensitivity')
    # ------------------------------------------------------------------------

    return LaunchDescription([
        # Expose the arguments so you can override them at launch-time
        DeclareLaunchArgument('channel_type',     default_value=channel_type,
                              description='Channel type (udp / serial)'),
        DeclareLaunchArgument('udp_ip',           default_value=udp_ip,
                              description='LIDAR IP if channel_type==udp'),
        DeclareLaunchArgument('udp_port',         default_value=udp_port,
                              description='LIDAR port if channel_type==udp'),
        DeclareLaunchArgument('frame_id',         default_value=frame_id,
                              description='Frame ID for /scan'),
        DeclareLaunchArgument('inverted',         default_value=inverted,
                              description='Invert scan data? (true / false)'),
        DeclareLaunchArgument('angle_compensate', default_value=angle_compensate,
                              description='Enable angle compensation?'),
        DeclareLaunchArgument('scan_mode',        default_value=scan_mode,
                              description='LIDAR scan mode'),

        # === SLLIDAR driver ==================================================
        Node(
            package='sllidar_ros2',
            executable='sllidar_node',
            name='sllidar_node',
            output='screen',
            parameters=[{
                'channel_type':     channel_type,
                'udp_ip':           udp_ip,
                'udp_port':         udp_port,
                'frame_id':         frame_id,
                'inverted':         inverted,
                'angle_compensate': angle_compensate,
                'scan_mode':        scan_mode
            }],
        ),
        # ---------------------------------------------------------------------
        #            ⬆️  NO RVIZ OR OTHER GUI NODES HERE
        # ---------------------------------------------------------------------
    ])
