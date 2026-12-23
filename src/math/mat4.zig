const std = @import("std");
const vec3 = @import("vec3.zig");
const quat = @import("quat.zig");

// you have no idea how hard it is to code this at 12 in the night. my math isn't mathing anymore. fuck me, honestly.
// I'll probably rewrite this to a general purpose Matrix function and then have Mat4 be an instance of it, but not tonight. it'll probably be easier tomorrow.

pub const Mat4 = struct {
    // Column-major layout: index = col * 4 + row
    data: [16]f32,

    pub const identity: Mat4 = .{
        .data = .{
            1.0, 0.0, 0.0, 0.0,
            0.0, 1.0, 0.0, 0.0,
            0.0, 0.0, 1.0, 0.0,
            0.0, 0.0, 0.0, 1.0,
        },
    };

    pub fn at(self: Mat4, row: usize, col: usize) f32 {
        return self.data[col * 4 + row];
    }

    pub fn set(self: *Mat4, row: usize, col: usize, val: f32) void {
        self.data[col * 4 + row] = val;
    }

    pub fn multiply(a: Mat4, b: Mat4) Mat4 {
        var out = std.mem.zeroes(Mat4);
        for (0..4) |col| {
            for (0..4) |row| {
                var sum: f32 = 0.0;
                for (0..4) |k| {
                    sum += a.at(row, k) * b.at(k, col);
                }
                out.set(row, col, sum);
            }
        }
        return out;
    }

    pub fn transpose(self: Mat4) Mat4 {
        var out: Mat4 = undefined;
        for (0..4) |col| {
            for (0..4) |row| {
                out.set(row, col, self.at(col, row));
            }
        }
        return out;
    }

    pub fn translation(v: vec3.Vec3) Mat4 {
        var out = identity;
        out.data[12] = v.x;
        out.data[13] = v.y;
        out.data[14] = v.z;
        return out;
    }

    pub fn scaling(s: vec3.Vec3) Mat4 {
        var out = std.mem.zeroes(Mat4);
        out.data[0] = s.x;
        out.data[5] = s.y;
        out.data[10] = s.z;
        out.data[15] = 1.0;
        return out;
    }

    /// Converts a quaternion into a 4x4 rotation matrix matching Quat.rotateVector.
    pub fn rotation(q_in: quat.Quat) Mat4 {
        const q = q_in.normalize();

        const xx = q.x * q.x;
        const yy = q.y * q.y;
        const zz = q.z * q.z;
        const xy = q.x * q.y;
        const xz = q.x * q.z;
        const yz = q.y * q.z;
        const wx = q.w * q.x;
        const wy = q.w * q.y;
        const wz = q.w * q.z;

        return .{
            .data = .{
                // Column 0
                1.0 - 2.0 * (yy + zz),
                2.0 * (xy + wz),
                2.0 * (xz - wy),
                0.0,
                // Column 1
                2.0 * (xy - wz),
                1.0 - 2.0 * (xx + zz),
                2.0 * (yz + wx),
                0.0,
                // Column 2
                2.0 * (xz + wy),
                2.0 * (yz - wx),
                1.0 - 2.0 * (xx + yy),
                0.0,
                // Column 3
                0.0,
                0.0,
                0.0,
                1.0,
            },
        };
    }

    // FUCK YOUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUUU.
    /// General 4x4 matrix inverse. Returns null if the matrix is singular.
    pub fn inverse(self: Mat4) ?Mat4 {
        const m = self.data;

        const c00 = m[5] * m[10] * m[15] - m[5] * m[11] * m[14] - m[9] * m[6] * m[15] + m[9] * m[7] * m[14] + m[13] * m[6] * m[11] - m[13] * m[7] * m[10];
        const c04 = -m[4] * m[10] * m[15] + m[4] * m[11] * m[14] + m[8] * m[6] * m[15] - m[8] * m[7] * m[14] - m[12] * m[6] * m[11] + m[12] * m[7] * m[10];
        const c08 = m[4] * m[9] * m[15] - m[4] * m[11] * m[13] - m[8] * m[5] * m[15] + m[8] * m[7] * m[13] + m[12] * m[5] * m[11] - m[12] * m[7] * m[9];
        const c12 = -m[4] * m[9] * m[14] + m[4] * m[10] * m[13] + m[8] * m[5] * m[14] - m[8] * m[6] * m[13] - m[12] * m[5] * m[10] + m[12] * m[6] * m[9];

        const det = m[0] * c00 + m[1] * c04 + m[2] * c08 + m[3] * c12;
        if (@abs(det) < 1e-8) return null;

        const inv_det = 1.0 / det;

        const c01 = -m[1] * m[10] * m[15] + m[1] * m[11] * m[14] + m[9] * m[2] * m[15] - m[9] * m[3] * m[14] - m[13] * m[2] * m[11] + m[13] * m[3] * m[10];
        const c05 = m[0] * m[10] * m[15] - m[0] * m[11] * m[14] - m[8] * m[2] * m[15] + m[8] * m[3] * m[14] + m[12] * m[2] * m[11] - m[12] * m[3] * m[10];
        const c09 = -m[0] * m[9] * m[15] + m[0] * m[11] * m[13] + m[8] * m[1] * m[15] - m[8] * m[3] * m[13] - m[12] * m[1] * m[11] + m[12] * m[3] * m[9];
        const c13 = m[0] * m[9] * m[14] - m[0] * m[10] * m[13] - m[8] * m[1] * m[14] + m[8] * m[2] * m[13] + m[12] * m[1] * m[10] - m[12] * m[2] * m[9];

        const c02 = m[1] * m[6] * m[15] - m[1] * m[7] * m[14] - m[5] * m[2] * m[15] + m[5] * m[3] * m[14] + m[13] * m[2] * m[7] - m[13] * m[3] * m[6];
        const c06 = -m[0] * m[6] * m[15] + m[0] * m[7] * m[14] + m[4] * m[2] * m[15] - m[4] * m[3] * m[14] - m[12] * m[2] * m[7] + m[12] * m[3] * m[6];
        const c10 = m[0] * m[5] * m[15] - m[0] * m[7] * m[13] - m[4] * m[1] * m[15] + m[4] * m[3] * m[13] + m[12] * m[1] * m[7] - m[12] * m[3] * m[5];
        const c14 = -m[0] * m[5] * m[14] + m[0] * m[6] * m[13] + m[4] * m[1] * m[14] - m[4] * m[2] * m[13] - m[12] * m[1] * m[6] + m[12] * m[2] * m[5];

        const c03 = -m[1] * m[6] * m[11] + m[1] * m[7] * m[10] + m[5] * m[2] * m[11] - m[5] * m[3] * m[10] - m[9] * m[2] * m[7] + m[9] * m[3] * m[6];
        const c07 = m[0] * m[6] * m[11] - m[0] * m[7] * m[10] - m[4] * m[2] * m[11] + m[4] * m[3] * m[10] + m[8] * m[2] * m[7] - m[8] * m[3] * m[6];
        const c11 = -m[0] * m[5] * m[11] + m[0] * m[7] * m[9] + m[4] * m[1] * m[11] - m[4] * m[3] * m[9] - m[8] * m[1] * m[7] + m[8] * m[3] * m[5];
        const c15 = m[0] * m[5] * m[10] - m[0] * m[6] * m[9] - m[4] * m[1] * m[10] + m[4] * m[2] * m[9] + m[8] * m[1] * m[6] - m[8] * m[2] * m[5];

        return .{
            .data = .{
                c00 * inv_det, c01 * inv_det, c02 * inv_det, c03 * inv_det,
                c04 * inv_det, c05 * inv_det, c06 * inv_det, c07 * inv_det,
                c08 * inv_det, c09 * inv_det, c10 * inv_det, c11 * inv_det,
                c12 * inv_det, c13 * inv_det, c14 * inv_det, c15 * inv_det,
            },
        };
    }
};
