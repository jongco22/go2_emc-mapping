# syntax=docker/dockerfile:1.4

# Historical filename kept for local workflow compatibility.
# This variant targets Jetson Orin / JetPack 5.1.1 (L4T R35.3.1), not x86_64.
ARG BASE_IMAGE=dustynv/ros:humble-desktop-l4t-r35.3.1
FROM ${BASE_IMAGE}

ARG ROS_DISTRO=humble
ARG CUPY_PACKAGE=cupy-cuda11x
ENV DEBIAN_FRONTEND=noninteractive \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    TZ=UTC \
    ROS_DISTRO=${ROS_DISTRO} \
    COLCON_TRACE= \
    CUDA_HOME=/usr/local/cuda \
    NVIDIA_VISIBLE_DEVICES=all \
    NVIDIA_DRIVER_CAPABILITIES=all \
    PIP_NO_CACHE_DIR=1

SHELL ["/bin/bash", "-lc"]

COPY docker/source_ros_setup.sh /usr/local/bin/source_ros_setup.sh
COPY docker/src.repos /tmp/src.repos
RUN chmod +x /usr/local/bin/source_ros_setup.sh

RUN curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
      -o /usr/share/keyrings/ros-archive-keyring.gpg \
    && echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] http://packages.ros.org/ros2/ubuntu $(. /etc/os-release && echo $UBUNTU_CODENAME) main" \
      > /etc/apt/sources.list.d/ros2.list

RUN apt-get update \
    && apt-get install -y --no-install-recommends software-properties-common \
    && add-apt-repository universe \
    && apt-get update \
    && apt-get install -y --no-install-recommends \
      locales tzdata \
      git curl gnupg2 lsb-release software-properties-common \
      build-essential cmake pkg-config \
      python3-pip python3-dev \
      python3-opencv \
      python3-colcon-common-extensions \
      python3-rosdep \
      python3-vcstool \
      python3-rosinstall-generator \
      python3-empy \
      python3-numpy \
      python3-scipy \
      python3-shapely \
      python3-ruamel.yaml \
      python3-yaml \
      python3-sklearn \
      libasio-dev \
      libbullet-dev \
      libcunit1-dev \
      libeigen3-dev \
      libpoco-dev \
      libtinyxml2-dev \
    && locale-gen en_US.UTF-8 \
    && update-locale LC_ALL=${LC_ALL} LANG=${LANG} \
    && rm -rf /var/lib/apt/lists/*

RUN rosdep init || true \
    && rosdep update

RUN mkdir -p /ros2_ws/src \
    && git clone -b ros2 https://github.com/leggedrobotics/elevation_mapping_cupy.git /ros2_ws/src/elevation_mapping_cupy \
    && vcs import /ros2_ws/src < /tmp/src.repos

RUN python3 -m pip install \
      "setuptools<70" \
      "wheel<0.43" \
      "importlib-metadata<5" \
    && python3 -m pip install \
      "numpy<2.0.0" \
      simple-parsing \
      transforms3d \
      "${CUPY_PACKAGE}" \
      "chainer==7.8.1"

WORKDIR /ros2_ws
RUN source /usr/local/bin/source_ros_setup.sh \
    && colcon build --packages-up-to semantic_sensor elevation_mapping_cupy --symlink-install

RUN sed -i 's/\[ -z "$PS1" \]/[ -z "${PS1:-}" ]/' /etc/bash.bashrc \
    && sed -i 's/\[ -n "${SUDO_USER}" -a -n "${SUDO_PS1}" \]/[ -n "${SUDO_USER:-}" -a -n "${SUDO_PS1:-}" ]/' /etc/bash.bashrc \
    && sed -i 's/\[ -n "$force_color_prompt" \]/[ -n "${force_color_prompt:-}" ]/' /root/.bashrc \
    && sed -i 's/\[ "$color_prompt" = yes \]/[ "${color_prompt:-}" = yes ]/' /root/.bashrc \
    && printf '\n# Auto-load ROS environments for interactive shells.\nif [ -n "${PS1:-}" ] && [ -x /usr/local/bin/source_ros_setup.sh ]; then\n  . /usr/local/bin/source_ros_setup.sh >/dev/null 2>&1 || true\nfi\n' >> /etc/bash.bashrc \
    && printf '\n# Auto-load ROS environments for interactive shells.\nif [ -x /usr/local/bin/source_ros_setup.sh ]; then\n  . /usr/local/bin/source_ros_setup.sh >/dev/null 2>&1 || true\nfi\n' >> /root/.bashrc

WORKDIR /workspace

CMD ["bash"]
