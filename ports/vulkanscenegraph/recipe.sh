# VulkanSceneGraph: a scene graph on Vulkan (the successor of OpenSceneGraph's
# design), with windows on QNX Screen. It needs a Vulkan driver on the target;
# there is no software fallback. The scene graph itself, the maths, reading and
# writing .vsgt/.vsgb files and the GLSL compiler work without a device.
VERSION=1.1.18; GIT=https://github.com/vsg-dev/VulkanSceneGraph.git; REF=v1.1.18
DEPS="glslang spirv-tools"
BUILDSYS=cmake
CMAKE_ARGS_EXTRA=( -DBUILD_SHARED_LIBS=ON -DVSG_SUPPORTS_ShaderCompiler=ON
                   -DVSG_SUPPORTS_ShaderOptimizer=ON -DVSG_SUPPORTS_Windowing=ON )
