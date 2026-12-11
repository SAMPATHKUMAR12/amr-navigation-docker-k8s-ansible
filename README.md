# Variant-Rich Autonomous Navigation for AMRs with ROS 2, Docker, Ansible & Kubernetes

**Evaluation of deployment approaches for virtualized, variant-rich sensing and navigation functionalities on Autonomous Mobile Robots (AMRs), using a ROS 2 framework and containerization.**

Research project (RP 3822) at the **Institute of Industrial Automation and Software Engineering (IAS), University of Stuttgart** (2025).

**Tech stack:** ROS 2 Humble · Nav2 · SLAM Toolbox · Gazebo · RViz2 · Docker & Docker Compose · Ansible · Kubernetes (K3s) · Bash · Python · FeatureIDE (Software Product Line Engineering) · Husarion ROSbot XL · SLAMTEC LPX-T1 LiDAR · Ubuntu 22.04

<!-- Export Figure 4.1 (system architecture) from the thesis and save it as docs/images/system_architecture.png -->
<p align="center">
  <img src="docs/images/system_architecture.png" width="800" alt="System architecture: from feature model to containerized deployment on real and simulated AMRs">
</p>

---

## Table of Contents
- [Overview](#overview)
- [Key features](#key-features)
- [Repository structure](#repository-structure)
- [System architecture](#system-architecture)
- [Prerequisites](#prerequisites)
- [Usage](#usage)
  - [1. Generate a navigation variant](#1-generate-a-navigation-variant)
  - [2. Deploy with SSH scripts](#2-deploy-with-ssh-scripts)
  - [3. Deploy with Ansible](#3-deploy-with-ansible)
  - [4. Deploy with Kubernetes (K3s)](#4-deploy-with-kubernetes-k3s)
  - [5. Run in Gazebo simulation](#5-run-in-gazebo-simulation)
- [Results](#results)
- [Future work](#future-work)
- [Acknowledgements](#acknowledgements)

---

## Overview

Industrial AMRs have to handle many different environments and tasks, but most robot software is built for one fixed configuration. This project combines **Software Product Line Engineering (SPLE)** with **ROS 2** to manage this variability:

1. **Develop** autonomous navigation (mapping, localization, path planning, obstacle avoidance) with the **Nav2 stack** and **SLAM Toolbox**.
2. **Generate software variants** from a feature model: features are selected in FeatureIDE, and a Python script turns the selection into a Nav2 parameter file. No source code changes are needed.
3. **Containerize** each ROS 2 function (robot drivers, LiDAR, SLAM, Nav2, goal sender) as its own Docker service.
4. **Deploy** the containers to a physical **ROSbot XL** with three approaches, and compare them: **automated SSH scripts**, **Ansible playbooks** and **Kubernetes (K3s)**.
5. **Validate** the same stack in a **Gazebo** simulation before running it on hardware.

## Key features

- **Feature-model-driven variants:** a FeatureIDE model of Nav2 (AMCL, planner server, controller server, BT navigator, costmaps, behavior server) is converted into a variant-specific `nav2_params.yaml`.
- **Multi-container ROS 2 stack:** `rosbot-xl`, `lidar`, `slamtoolbox`, `nav2-stack` and `send-goal` services, orchestrated with Docker Compose and communicating over ROS 2 DDS.
- **Three automated deployment pipelines:** SSH, Ansible and Kubernetes. Each one transfers the configuration, pulls the latest images, removes outdated containers and starts the new stack.
- **Sim-to-real workflow:** the same navigation stack runs in Gazebo and on the real ROSbot XL.
- **Scripted navigation goals:** a list of waypoints is passed on the command line and executed autonomously.

## Repository structure

The project is split across branches:

| Branch | Content |
|---|---|
| `rosbot_xl_hardware` | Containerized navigation stack, feature-model variant generator and deployment scripts (SSH, Ansible, Kubernetes) for the physical ROSbot XL |
| `gazebo_simulation` | Gazebo simulation of the ROSbot XL with Nav2 and SLAM Toolbox |
| `main` | Project overview (this README) |

<!-- Adjust the branch descriptions if they don't match exactly -->

## System architecture

### Navigation pipeline
The ROSbot XL hardware and the LiDAR driver are brought up first. SLAM Toolbox then localizes the robot in a saved map, and Nav2 plans global paths and controls local motion. Goals are sent from RViz or from a Python script.

<!-- Export Figure 4.2 from the thesis -->
<p align="center">
  <img src="docs/images/navigation_pipeline.png" width="700" alt="Autonomous navigation with Nav2 and SLAM Toolbox">
</p>

### Software variant generation
`nav2_params.yaml` (baseline) → feature selection in **FeatureIDE** → `default.xml` → Python script → `new_variant_nav2_config.yaml`

<!-- Export Figure 4.3 from the thesis -->
<p align="center">
  <img src="docs/images/variant_pipeline.png" width="700" alt="Pipeline for generating a new software variant">
</p>

### Containerization and deployment

<!-- Export Figures 4.4 and 4.6 from the thesis -->
<table>
  <tr>
    <th>Multi-container setup (Docker Compose)</th>
    <th>SSH / Ansible / Kubernetes deployment</th>
  </tr>
  <tr>
    <td><img src="docs/images/docker_compose_setup.png" width="420" alt="Multi-container setup"></td>
    <td><img src="docs/images/deployment_approaches.png" width="420" alt="Deployment approaches"></td>
  </tr>
</table>

## Prerequisites

**Development machine**
- Ubuntu 22.04 LTS with **ROS 2 Humble**
- Nav2 and SLAM Toolbox: `sudo apt install ros-humble-navigation2 ros-humble-nav2-bringup ros-humble-slam-toolbox`
- Gazebo: `sudo apt install ros-humble-gazebo-ros-pkgs ros-humble-gazebo-ros2-control`
- Docker and Docker Compose
- Ansible: `sudo apt install ansible`
- FeatureIDE (Eclipse plugin) for editing the feature model
- Robot packages: [husarion/rosbot_xl_ros](https://github.com/husarion/rosbot_xl_ros)

**Robot (AMR)**
- Husarion ROSbot XL with a SLAMTEC LPX-T1 LiDAR
- Docker installed (and K3s for the Kubernetes approach)
- Passwordless SSH access from the development machine:
  ```bash
  ssh-keygen -t ed25519
  ssh-copy-id <user>@<amr-ip-address>
  ```
- The Kubernetes scripts need sudo on the robot. Provide the password as an environment variable instead of storing it in the scripts:
  ```bash
  export SUDO_PASSWORD=<robot-sudo-password>
  ```

## Usage

### 1. Generate a navigation variant
1. Open the feature model in FeatureIDE and select the features you need (planner, controller, costmap settings, etc.).
2. Export the configuration as `default.xml`.
3. Generate the Nav2 parameter file:
   ```bash
   python python_script_to_update_nav2_config.py
   ```
   This creates `new_variant_nav2_config.yaml`, which the deployment scripts use.

### 2. Deploy with SSH scripts
```bash
# Deploy the containers to the AMR. Goals are "x,y,w" waypoints separated by ";"
./ssh_amr_deploy.sh "2,2,1;-2,-2,1;2,-2,1;-2,1,1;0,0,1"

# Visualize the robot and interact with it in RViz
ros2 launch nav2_bringup_custom rviz_launch.py

# Stop and remove all ROS 2 containers on the AMR
./ssh_amr_cleanup.sh
```

### 3. Deploy with Ansible
```bash
ansible-playbook -i hosts.ini ansible_amr_deploy.yml --extra-vars "goals='2,1,1;1,1,1'"

ros2 launch nav2_bringup_custom rviz_launch.py

ansible-playbook -i hosts.ini ansible_amr_cleanup.yml
```
Put the robot's IP address and user in `hosts.ini`.

### 4. Deploy with Kubernetes (K3s)
```bash
./k8s_deploy.sh

ros2 launch nav2_bringup_custom rviz_launch.py

./k8s_cleanup.sh
```

### 5. Run in Gazebo simulation
Switch to the `gazebo_simulation` branch and follow the instructions there. The simulated ROSbot XL is spawned in a Gazebo world, mapped with SLAM and driven to goals set in RViz.

<!-- Export Figures 3.18 and 3.20 from the thesis -->
<table>
  <tr>
    <th>ROSbot XL in Gazebo</th>
    <th>Goal assignment and path planning in RViz</th>
  </tr>
  <tr>
    <td><img src="docs/images/gazebo_world.png" width="420" alt="Gazebo simulation world"></td>
    <td><img src="docs/images/rviz_path_planning.png" width="420" alt="Path planning in RViz"></td>
  </tr>
</table>

## Results

- Containerized ROS 2 services were deployed **consistently on both the Gazebo simulation and the physical ROSbot XL**, which enabled fast development and test cycles.
- Navigation variants could be created **from the feature model alone**, without changing source code.
- Comparison of the deployment approaches:

| Approach | Strengths | Limitations | Best for |
|---|---|---|---|
| **SSH scripts** | Lightweight, direct control, easy to debug and add to CI/CD | No orchestration or self-healing; every robot needs its own connection | Single robots and mid-sized setups |
| **Ansible** | Idempotent, repeatable playbooks; central fleet management; error handling | Initial setup (inventory, playbooks); slight overhead | Larger fleets that need structured automation |
| **Kubernetes (K3s)** | Self-healing, rolling updates, fleet-wide scalability | Computing overhead on the robot; steep learning curve; needs a stable network | Large, complex AMR fleets |

For a single robot, the **automated SSH approach** offered the best balance of simplicity and reliability. Ansible and Kubernetes become more valuable as the fleet grows.

## Future work
- CI/CD pipelines that automatically test navigation scenarios in simulation
- Plug-and-play support for more sensors (stereo cameras, ultrasonic sensors)
- Dynamic reconfiguration and management of larger AMR fleets

## Acknowledgements
- **Examiner:** Prof. Dr.-Ing. Dr. h.c. Michael Weyrich, IAS, University of Stuttgart
- **Supervisor:** Lennard Hettich, M.Sc.
- [Husarion](https://husarion.com/) for the ROSbot XL ROS 2 packages
- The [Nav2](https://navigation.ros.org/) and [SLAM Toolbox](https://github.com/SteveMacenski/slam_toolbox) communities
