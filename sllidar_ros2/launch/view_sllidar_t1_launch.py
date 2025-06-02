#!/usr/bin/env python3

import os
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import LaunchConfiguration
from launch_ros.actions import Node

def generate_launch_description():
    channel_type     = LaunchConfiguration('channel_type', default='udp')
    udp_ip           = LaunchConfiguration('udp_ip', default='192.168.11.2')
    udp_port         = LaunchConfiguration('udp_port', default='8089')
    frame_id         = LaunchConfiguration('frame_id', default='laser')
    inverted         = LaunchConfiguration('inverted', default='false')
    angle_compensate = LaunchConfiguration('angle_compensate', default='true')
    scan_mode        = LaunchConfiguration('scan_mode', default='Sensitivity')

    return LaunchDescription([

        DeclareLaunchArgument('channel_type', default_value=channel_type,
                              description='Channel type of lidar'),

        DeclareLaunchArgument('udp_ip', default_value=udp_ip,
                              description='UDP IP address of the lidar'),

        DeclareLaunchArgument('udp_port', default_value=udp_port,
                              description='UDP port of the lidar'),

        DeclareLaunchArgument('frame_id', default_value=frame_id,
                              description='Frame ID for laser scan'),

        DeclareLaunchArgument('inverted', default_value=inverted,
                              description='Invert scan data (true/false)'),

        DeclareLaunchArgument('angle_compensate', default_value=angle_compensate,
                              description='Enable angle compensation (true/false)'),

        DeclareLaunchArgument('scan_mode', default_value=scan_mode,
                              description='Lidar scan mode'),

        Node(
            package='sllidar_ros2',
            executable='sllidar_node',
            name='sllidar_node',
            parameters=[{
                'channel_type':     channel_type,
                'udp_ip':           udp_ip,
                'udp_port':         udp_port,
                'frame_id':         frame_id,
                'inverted':         inverted,
                'angle_compensate': angle_compensate,
                'scan_mode':        scan_mode
            }],
            output='screen',
        ),
    ])
