#!/usr/bin/env python3

import rclpy
from rclpy.node import Node
from nav2_msgs.action import NavigateToPose
from rclpy.action import ActionClient
from geometry_msgs.msg import PoseStamped
import tf2_ros
import time
from rclpy.duration import Duration
from builtin_interfaces.msg import Time as TimeMsg

class MultiPointNav(Node):
    def __init__(self):
        super().__init__('multi_point_nav')
        self._client = ActionClient(self, NavigateToPose, 'navigate_to_pose')
        self.tf_buffer = tf2_ros.Buffer()
        self.tf_listener = tf2_ros.TransformListener(self.tf_buffer, self)

        self.goals = [
            (2.0, 2.0, 1.0),  # (x, y, w)
            (-2.0, -2.0, 1.0),
            (2.0, -2.0, 1.0),
            (-2.0, 1.0, 1.0),
            (0.0, 0.0, 1.0)
        ]

        # Start checking for TF availability
        self.timer = self.create_timer(1.0, self.check_tf_ready)

    def check_tf_ready(self):
        try:
            trans = self.tf_buffer.lookup_transform(
                'map', 'base_link', rclpy.time.Time(), timeout=Duration(seconds=1)
            )
            self.get_logger().info("TF available: map → base_link.")
            self.timer.cancel()  # Stop checking
            self.send_next_goal()
        except:
            self.get_logger().info("Waiting for map → base_link transform...")

    def send_next_goal(self):
        if not self.goals:
            self.get_logger().info('✅ All goals reached.')
            rclpy.shutdown()
            return

        x, y, w = self.goals.pop(0)
        goal_msg = NavigateToPose.Goal()
        goal_msg.pose.header.frame_id = 'map'
        goal_msg.pose.header.stamp = self.get_clock().now().to_msg()
        goal_msg.pose.pose.position.x = x
        goal_msg.pose.pose.position.y = y
        goal_msg.pose.pose.orientation.w = w

        self.get_logger().info(f"📍 Sending goal to ({x:.2f}, {y:.2f})")
        self._client.wait_for_server()
        self._send_goal_future = self._client.send_goal_async(goal_msg)
        self._send_goal_future.add_done_callback(self.goal_response_callback)

    def goal_response_callback(self, future):
        goal_handle = future.result()
        if not goal_handle.accepted:
            self.get_logger().warn('Goal rejected ❌')
            self.send_next_goal()
            return

        self.get_logger().info('Goal accepted ✅')
        self._get_result_future = goal_handle.get_result_async()
        self._get_result_future.add_done_callback(self.result_callback)

    def result_callback(self, future):
        result = future.result().result
        self.get_logger().info('🏁 Goal reached.')
        time.sleep(1.0)  # Optional: short delay before next goal
        self.send_next_goal()


def main(args=None):
    rclpy.init(args=args)
    node = MultiPointNav()
    rclpy.spin(node)

if __name__ == '__main__':
    main()
