const std = @import("std");
const vec3 = @import("vec3.zig");

pub const identity = Quat{
    .w = 1,
    .x = 0,
    .y = 0,
    .z = 0,
};

pub const Quat = struct {
    w: f32,
    x: f32,
    y: f32,
    z: f32,

    pub fn fromAxisAngle(axis: vec3.Vec3, angle: f32) Quat {
        const len = vec3.Vec3.length(axis);
        if (len == 0) return identity;

        const half_angle = angle * 0.5;
        const s = @sin(half_angle) / len;
        return .{
            .w = @cos(half_angle),
            .x = axis.x * s,
            .y = axis.y * s,
            .z = axis.z * s,
        };
    }

    pub fn multiply(a: Quat, b: Quat) Quat {
        return .{
            .w = a.w * b.w - a.x * b.x - a.y * b.y - a.z * b.z,
            .x = a.w * b.x + a.x * b.w + a.y * b.z - a.z * b.y,
            .y = a.w * b.y - a.x * b.z + a.y * b.w + a.z * b.x,
            .z = a.w * b.z + a.x * b.y - a.y * b.x + a.z * b.w,
        };
    }

    pub fn dot(a: Quat, b: Quat) f32 {
        return a.w * b.w + a.x * b.x + a.y * b.y + a.z * b.z;
    }

    pub fn magnitude(q: Quat) f32 {
        return @sqrt(dot(q, q));
    }

    pub fn normalize(q: Quat) Quat {
        const mag = q.magnitude();
        if (mag == 0) return identity;
        const inv_mag = 1.0 / mag;
        return .{
            .w = q.w * inv_mag,
            .x = q.x * inv_mag,
            .y = q.y * inv_mag,
            .z = q.z * inv_mag,
        };
    }

    pub fn conjugate(q: Quat) Quat {
        return .{
            .w = q.w,
            .x = -q.x,
            .y = -q.y,
            .z = -q.z,
        };
    }

    pub fn rotateVector(q: Quat, v: vec3.Vec3) vec3.Vec3 {
        const tx = 2.0 * (q.y * v.z - q.z * v.y);
        const ty = 2.0 * (q.z * v.x - q.x * v.z);
        const tz = 2.0 * (q.x * v.y - q.y * v.x);

        return .{
            .x = v.x + q.w * tx + (q.y * tz - q.z * ty),
            .y = v.y + q.w * ty + (q.z * tx - q.x * tz),
            .z = v.z + q.w * tz + (q.x * ty - q.y * tx),
        };
    }

    pub fn slerp(a: Quat, b: Quat, t: f32) Quat {
        var b_adj = b;
        var cos_theta = a.dot(b);

        if (cos_theta < 0.0) {
            b_adj = .{ .w = -b.w, .x = -b.x, .y = -b.y, .z = -b.z };
            cos_theta = -cos_theta;
        }

        if (cos_theta > 0.9995) {
            const result = Quat{
                .w = a.w + t * (b_adj.w - a.w),
                .x = a.x + t * (b_adj.x - a.x),
                .y = a.y + t * (b_adj.y - a.y),
                .z = a.z + t * (b_adj.z - a.z),
            };
            return result.normalize();
        }

        cos_theta = std.math.clamp(cos_theta, -1.0, 1.0);
        const theta = std.math.acos(cos_theta);
        const sin_theta = @sin(theta);

        const scale_a = @sin((1.0 - t) * theta) / sin_theta;
        const scale_b = @sin(t * theta) / sin_theta;

        return Quat.normalize(.{
            .w = scale_a * a.w + scale_b * b_adj.w,
            .x = scale_a * a.x + scale_b * b_adj.x,
            .y = scale_a * a.y + scale_b * b_adj.y,
            .z = scale_a * a.z + scale_b * b_adj.z,
        });
    }
};
