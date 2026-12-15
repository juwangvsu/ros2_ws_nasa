RealSense D455 compressed image streams
======================================

Tests used the D455 on USB 3.2 with ROS 2 Humble, realsense2_camera
4.51.1, and librealsense 2.53.1 from ~/ros2_ws2.

Verified depth profiles
-----------------------

Color ran at 424 x 240 at 15 FPS in every measurement below. The driver
published JPEG color and PNG-compressed 16-bit depth. Each measurement
ran for six seconds after both compressed topics delivered frames.

Depth profile                Received depth rate   Driver CPU   Driver RSS
424 x 240 at 5 FPS                       5.00 Hz       16.2%   111.5 MiB
640 x 480 at 5 FPS                       5.01 Hz       17.2%   118.2 MiB
848 x 480 at 5 FPS                       5.00 Hz       20.1%   122.0 MiB
640 x 480 at 15 FPS                     15.01 Hz       29.8%   118.4 MiB
848 x 480 at 30 FPS (baseline)          30.10 Hz       59.7%   121.8 MiB

CPU is a percentage of one core. RSS is the driver's resident memory.

- Use 424,240,5 for the lowest measured CPU and memory use.
- Use 640,480,5 for more depth detail at 5 Hz.
- Use 640,480,15 when the application needs at least 10 Hz.

Run the camera
--------------

This command uses the measured 640 x 480 at 5 FPS depth profile and
keeps color at the benchmark setting of 424 x 240 at 15 FPS.

  source ~/ros2_ws2/install/setup.bash
  ros2 run realsense2_camera realsense2_camera_node --ros-args \
    -p enable_color:=true -p enable_depth:=true \
    -p enable_infra1:=false -p enable_infra2:=false \
    -p enable_gyro:=false -p enable_accel:=false \
    -p 'rgb_camera.profile:=424,240,15' \
    -p 'depth_module.profile:=640,480,5' \
    -p 'color.image_raw.enable_pub_plugins:=[image_transport/compressed]' \
    -p 'depth.image_rect_raw.enable_pub_plugins:=[image_transport/compressedDepth]'

The workspace's run_real.sh selects 424 x 240 at 5 FPS for color and
640 x 480 at 5 FPS for depth. The CPU and memory figures above were
measured with color at 15 FPS.

Check live delivery from a second terminal in the same ROS domain.

  source ~/ros2_ws2/install/setup.bash
  ros2 topic hz /color/image_raw/compressed
  ros2 topic hz /depth/image_rect_raw/compressedDepth

Both topics carry sensor_msgs/msg/CompressedImage. Run each rate check
while the driver is running and stop the foreground driver with Ctrl-C.

Profile selection notes
-----------------------

- The D455 has no native 10 FPS depth profile. Use 15 FPS capture and
  throttle downstream if the consumer specifically requires 10 Hz.
- The camera advertised 424 x 240 at 15 FPS for depth, but startup
  failed with a USB probe-commit error. 424 x 240 at 5 FPS delivered
  frames successfully.
- Check the driver's "Open profile" log and the received topic rate
  after changing profiles. In testing, the driver rejected
  640 x 400 at 25 FPS and fell back to 848 x 480 at 30 FPS.
