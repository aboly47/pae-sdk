const vec3 = @import("math/vec3.zig");
const quat = @import("math/quat.zig");

// X: left/right
// Y: up/down
// Z: forward/backward
// Position: World-space displacement
// Rotation: Quaternion representing orientation.
// Scale: independent scaling along each axis.

pub const Transform = struct {
    position: vec3.Vec3,
    rotation: quat.Quat,
    scale: vec3.Vec3,

    pub fn init() Transform {
        return .{
            .position = vec3.zero,
            .rotation = quat.identity,
            .scale = vec3.one,
        };
    }

    pub fn translate(self: *Transform, offset: vec3.Vec3) void {
        self.position = vec3.Vec3.add(self.position, offset);
    }

    pub fn rotate(self: *Transform, offset: quat.Quat) void {
        self.rotation = quat.Quat.normalize(
            quat.Quat.multiply(self.rotation, offset),
        );
    }

    pub fn rescale(self: *Transform, scale: vec3.Vec3) void {
        self.scale = vec3.Vec3.multiply(self.scale, scale);
    }

    pub fn setScale(self: *Transform, scale: vec3.Vec3) void {
        self.scale = scale;
    }
};
