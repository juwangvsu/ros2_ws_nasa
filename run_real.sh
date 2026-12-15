#this run at panda5, host
cd ~/ros2_ws2
. install/setup.bash
ros2 run realsense2_camera realsense2_camera_node --ros-args \
    -p enable_color:=true \
    -p enable_depth:=true \
    -p enable_infra1:=false \
    -p enable_infra2:=false \
    -p enable_gyro:=false \
    -p enable_accel:=false \
    -p 'rgb_camera.profile:=424,240,5' \
    -p 'depth_module.profile:=640,480,5' \
    -p 'color.image_raw.enable_pub_plugins:=[image_transport/compressed]' \
    -p 'depth.image_rect_raw.enable_pub_plugins:=[image_transport/compressedDepth]'

