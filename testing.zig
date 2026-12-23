//! TESTING STUFF FUCK YOU
//! Run with: zig test testing.zig
//!
//! Each source file gets its own section: a struct, so that names can't clash
//! between sections. Register every new section in the `test` block below,
//! otherwise its tests are silently skipped.

const std = @import("std");
const testing = std.testing;

test {
    _ = transform_tests;
}

// ===========================================================================
// transform.zig
// ===========================================================================

const transform_tests = struct {
    const constants = @import("src/math/constants.zig");
    const vec3 = @import("src/math/vec3.zig");
    const transform = @import("src/transform.zig");

    const pi = constants.pi;
    const tau = constants.tau;
    const half_pi = constants.half_pi;
    const inv_pi = constants.inv_pi;
    const quarter_turn = constants.quarter_turn;
    const half_turn = constants.half_turn;
    const full_turn = constants.full_turn;

    const zero_vec3 = vec3.zero;
    const one_vec3 = vec3.one;
    const Vec3 = vec3.Vec3;
    const Transform = transform.Transform;

    const tolerance: f32 = 1e-6;

    fn vec(x: f32, y: f32, z: f32) Vec3 {
        return .{ .x = x, .y = y, .z = z };
    }

    fn expectVec3(expected: Vec3, actual: Vec3) !void {
        try testing.expectApproxEqAbs(expected.x, actual.x, tolerance);
        try testing.expectApproxEqAbs(expected.y, actual.y, tolerance);
        try testing.expectApproxEqAbs(expected.z, actual.z, tolerance);
    }

    fn expectTransform(t: Transform, position: Vec3, rotation: Vec3, scale: Vec3) !void {
        try expectVec3(position, t.position);
        try expectVec3(rotation, t.rotation);
        try expectVec3(scale, t.scale);
    }

    /// A transform with a different value in every component, so that a method
    /// touching the wrong field or axis is detected.
    fn sample() Transform {
        return .{
            .position = vec(1, 2, 3),
            .rotation = vec(0.25, 0.5, 0.75),
            .scale = vec(2, 4, 8),
        };
    }

    // ---------------------------------------------------------------------------
    // Constants
    // ---------------------------------------------------------------------------

    test "constants: pi family has the expected values" {
        try testing.expectApproxEqAbs(@as(f32, 3.14159265), pi, tolerance);
        try testing.expectApproxEqAbs(@as(f32, 6.28318531), tau, tolerance);
        try testing.expectApproxEqAbs(@as(f32, 1.57079633), half_pi, tolerance);
        try testing.expectApproxEqAbs(@as(f32, 0.31830989), inv_pi, tolerance);
    }

    test "constants: turns have the expected values in radians" {
        try testing.expectApproxEqAbs(@as(f32, 1.57079633), quarter_turn, tolerance);
        try testing.expectApproxEqAbs(@as(f32, 3.14159265), half_turn, tolerance);
        try testing.expectApproxEqAbs(@as(f32, 6.28318531), full_turn, tolerance);
    }

    test "constants: related values agree with each other" {
        try testing.expectApproxEqAbs(@as(f32, 1), pi * inv_pi, tolerance);
        try testing.expectApproxEqAbs(tau, full_turn, tolerance);
        try testing.expectApproxEqAbs(half_turn, 2 * quarter_turn, tolerance);
        try testing.expectApproxEqAbs(full_turn, 2 * half_turn, tolerance);
    }

    test "constants: zero_vec3 and one_vec3" {
        try expectVec3(vec(0, 0, 0), zero_vec3);
        try expectVec3(vec(1, 1, 1), one_vec3);
    }

    // ---------------------------------------------------------------------------
    // Vec3.add
    // ---------------------------------------------------------------------------

    test "Vec3.add: adds each axis independently" {
        try expectVec3(vec(11, 22, 33), Vec3.add(vec(1, 2, 3), vec(10, 20, 30)));
    }

    test "Vec3.add: handles negative and fractional values" {
        try expectVec3(vec(-0.5, 0, -7.25), Vec3.add(vec(1.5, -4, -7), vec(-2, 4, -0.25)));
    }

    test "Vec3.add: zero is the identity" {
        const v = vec(3, -5, 7);
        try expectVec3(v, Vec3.add(v, zero_vec3));
        try expectVec3(v, Vec3.add(zero_vec3, v));
    }

    test "Vec3.add: is commutative" {
        const a = vec(1.25, -2, 3);
        const b = vec(-4, 5.5, 6);
        try expectVec3(Vec3.add(a, b), Vec3.add(b, a));
    }

    test "Vec3.add: does not modify its inputs" {
        var a = vec(1, 2, 3);
        var b = vec(4, 5, 6);
        _ = Vec3.add(a, b);
        _ = &a;
        _ = &b;
        try expectVec3(vec(1, 2, 3), a);
        try expectVec3(vec(4, 5, 6), b);
    }

    // ---------------------------------------------------------------------------
    // Vec3.multiply
    // ---------------------------------------------------------------------------

    test "Vec3.multiply: multiplies component by component" {
        try expectVec3(vec(10, 40, 90), Vec3.multiply(vec(1, 2, 3), vec(10, 20, 30)));
    }

    test "Vec3.multiply: handles negative and fractional factors" {
        try expectVec3(vec(-1, 6, 2), Vec3.multiply(vec(2, -3, 8), vec(-0.5, -2, 0.25)));
    }

    test "Vec3.multiply: one is the identity and zero annihilates" {
        const v = vec(3, -5, 7);
        try expectVec3(v, Vec3.multiply(v, one_vec3));
        try expectVec3(zero_vec3, Vec3.multiply(v, zero_vec3));
    }

    test "Vec3.multiply: is commutative" {
        const a = vec(1.25, -2, 3);
        const b = vec(-4, 5.5, 6);
        try expectVec3(Vec3.multiply(a, b), Vec3.multiply(b, a));
    }

    // ---------------------------------------------------------------------------
    // Vec3.subtract
    // ---------------------------------------------------------------------------

    test "Vec3.subtract: subtracts each axis independently" {
        try expectVec3(vec(9, 18, 27), Vec3.subtract(vec(10, 20, 30), vec(1, 2, 3)));
    }

    test "Vec3.subtract: handles negative and fractional values" {
        try expectVec3(vec(3.5, -8, -6.75), Vec3.subtract(vec(1.5, -4, -7), vec(-2, 4, -0.25)));
    }

    test "Vec3.subtract: zero is the right identity and self gives zero" {
        const v = vec(3, -5, 7);
        try expectVec3(v, Vec3.subtract(v, zero_vec3));
        try expectVec3(zero_vec3, Vec3.subtract(v, v));
    }

    test "Vec3.subtract: swapping the operands negates the result" {
        const a = vec(1.25, -2, 3);
        const b = vec(-4, 5.5, 6);
        try expectVec3(vec(5.25, -7.5, -3), Vec3.subtract(a, b));
        try expectVec3(vec(-5.25, 7.5, 3), Vec3.subtract(b, a));
    }

    // ---------------------------------------------------------------------------
    // Vec3.divide
    // ---------------------------------------------------------------------------

    test "Vec3.divide: divides component by component" {
        try expectVec3(vec(10, 5, 2), Vec3.divide(vec(20, 20, 20), vec(2, 4, 10)));
    }

    test "Vec3.divide: handles negative and fractional divisors" {
        try expectVec3(vec(-4, 1.5, 32), Vec3.divide(vec(2, -3, 8), vec(-0.5, -2, 0.25)));
    }

    test "Vec3.divide: one is the identity" {
        const v = vec(3, -5, 7);
        try expectVec3(v, Vec3.divide(v, one_vec3));
    }

    test "Vec3.divide: division by zero follows IEEE rules" {
        const r = Vec3.divide(vec(1, -1, 0), zero_vec3);
        try testing.expect(std.math.isPositiveInf(r.x));
        try testing.expect(std.math.isNegativeInf(r.y));
        try testing.expect(std.math.isNan(r.z));
    }

    // ---------------------------------------------------------------------------
    // Vec3.dot
    // ---------------------------------------------------------------------------

    test "Vec3.dot: sums the component products" {
        try testing.expectApproxEqAbs(@as(f32, 32), Vec3.dot(vec(1, 2, 3), vec(4, 5, 6)), tolerance);
    }

    test "Vec3.dot: is zero for perpendicular vectors" {
        try testing.expectApproxEqAbs(@as(f32, 0), Vec3.dot(vec(1, 0, 0), vec(0, 1, 0)), tolerance);
        try testing.expectApproxEqAbs(@as(f32, 0), Vec3.dot(vec(2, 3, 0), vec(-3, 2, 5)), tolerance);
    }

    test "Vec3.dot: is negative for opposing vectors" {
        try testing.expectApproxEqAbs(@as(f32, -14), Vec3.dot(vec(1, 2, 3), vec(-1, -2, -3)), tolerance);
    }

    test "Vec3.dot: is commutative" {
        const a = vec(1.25, -2, 3);
        const b = vec(-4, 5.5, 6);
        try testing.expectApproxEqAbs(Vec3.dot(a, b), Vec3.dot(b, a), tolerance);
    }

    // ---------------------------------------------------------------------------
    // Vec3.cross
    // ---------------------------------------------------------------------------

    test "Vec3.cross: basis vectors follow the cyclic order" {
        const x = vec(1, 0, 0);
        const y = vec(0, 1, 0);
        const z = vec(0, 0, 1);
        try expectVec3(z, Vec3.cross(x, y));
        try expectVec3(x, Vec3.cross(y, z));
        try expectVec3(y, Vec3.cross(z, x));
    }

    test "Vec3.cross: computes a general product" {
        try expectVec3(vec(-3, 6, -3), Vec3.cross(vec(1, 2, 3), vec(4, 5, 6)));
    }

    test "Vec3.cross: is anticommutative" {
        const a = vec(1, 2, 3);
        const b = vec(4, 5, 6);
        try expectVec3(vec(3, -6, 3), Vec3.cross(b, a));
    }

    test "Vec3.cross: parallel vectors give zero" {
        const v = vec(1, -2, 3);
        try expectVec3(zero_vec3, Vec3.cross(v, v));
        try expectVec3(zero_vec3, Vec3.cross(v, vec(-2, 4, -6)));
    }

    test "Vec3.cross: result is perpendicular to both inputs" {
        const a = vec(2, -3, 4);
        const b = vec(5, 1, -2);
        const c = Vec3.cross(a, b);
        try testing.expectApproxEqAbs(@as(f32, 0), Vec3.dot(a, c), tolerance);
        try testing.expectApproxEqAbs(@as(f32, 0), Vec3.dot(b, c), tolerance);
    }

    // ---------------------------------------------------------------------------
    // Vec3.length
    // ---------------------------------------------------------------------------

    test "Vec3.length: computes the Euclidean length" {
        try testing.expectApproxEqAbs(@as(f32, 7), Vec3.length(vec(2, 3, 6)), tolerance);
    }

    test "Vec3.length: ignores the signs of the components" {
        try testing.expectApproxEqAbs(@as(f32, 7), Vec3.length(vec(-2, -3, -6)), tolerance);
    }

    test "Vec3.length: zero vector has zero length" {
        try testing.expectEqual(@as(f32, 0), Vec3.length(zero_vec3));
    }

    // ---------------------------------------------------------------------------
    // Vec3.normalize
    // ---------------------------------------------------------------------------

    test "Vec3.normalize: scales to unit length and keeps direction" {
        try expectVec3(vec(0.6, 0, -0.8), Vec3.normalize(vec(3, 0, -4)));
        try testing.expectApproxEqAbs(@as(f32, 1), Vec3.length(Vec3.normalize(vec(1, 2, 3))), tolerance);
    }

    test "Vec3.normalize: a unit vector is unchanged" {
        try expectVec3(vec(0, -1, 0), Vec3.normalize(vec(0, -1, 0)));
    }

    test "Vec3.normalize: zero vector stays zero" {
        try expectVec3(zero_vec3, Vec3.normalize(zero_vec3));
    }

    // ---------------------------------------------------------------------------
    // Transform.init
    // ---------------------------------------------------------------------------

    test "Transform.init: zero position and rotation, unit scale" {
        try expectTransform(Transform.init(), vec(0, 0, 0), vec(0, 0, 0), vec(1, 1, 1));
    }

    test "Transform.init: instances are independent" {
        var a = Transform.init();
        const b = Transform.init();
        a.translate(vec(1, 1, 1));
        try expectVec3(vec(0, 0, 0), b.position);
        try expectVec3(vec(0, 0, 0), zero_vec3);
    }

    // ---------------------------------------------------------------------------
    // Transform.translate
    // ---------------------------------------------------------------------------

    test "Transform.translate: changes only position" {
        var t = sample();
        t.translate(vec(10, 20, 30));
        try expectTransform(t, vec(11, 22, 33), sample().rotation, sample().scale);
    }

    test "Transform.translate: calls accumulate and can be undone" {
        var t = Transform.init();
        t.translate(vec(5, -2, 3));
        t.translate(vec(1, 1, 1));
        try expectVec3(vec(6, -1, 4), t.position);
        t.translate(vec(-6, 1, -4));
        try expectVec3(zero_vec3, t.position);
    }

    test "Transform.translate: offset may be the current position" {
        var t = sample();
        t.translate(t.position);
        try expectVec3(vec(2, 4, 6), t.position);
    }

    // ---------------------------------------------------------------------------
    // Transform.rotate
    // ---------------------------------------------------------------------------

    test "Transform.rotate: changes only rotation" {
        var t = sample();
        t.rotate(vec(1, 2, 3));
        try expectTransform(t, sample().position, vec(1.25, 2.5, 3.75), sample().scale);
    }

    test "Transform.rotate: calls accumulate" {
        var t = Transform.init();
        t.rotate(vec(quarter_turn, 0, -quarter_turn));
        t.rotate(vec(quarter_turn, half_turn, -quarter_turn));
        try expectVec3(vec(half_turn, half_turn, -half_turn), t.rotation);
    }

    test "Transform.rotate: angles are not wrapped" {
        var t = Transform.init();
        t.rotate(vec(full_turn, -full_turn, full_turn + half_turn));
        try expectVec3(vec(full_turn, -full_turn, full_turn + half_turn), t.rotation);
    }

    // ---------------------------------------------------------------------------
    // Transform.rescale
    // ---------------------------------------------------------------------------

    test "Transform.rescale: changes only scale" {
        var t = sample();
        t.rescale(vec(3, 0.5, -1));
        try expectTransform(t, sample().position, sample().rotation, vec(6, 2, -8));
    }

    test "Transform.rescale: factors compound" {
        var t = Transform.init();
        t.rescale(vec(2, 3, 4));
        t.rescale(vec(5, 0.5, 0.25));
        try expectVec3(vec(10, 1.5, 1), t.scale);
    }

    test "Transform.rescale: a zero factor cannot be undone by rescaling" {
        var t = sample();
        t.rescale(vec(0, 1, 1));
        t.rescale(vec(100, 1, 1));
        try expectVec3(vec(0, 4, 8), t.scale);
    }

    // ---------------------------------------------------------------------------
    // Transform.setScale
    // ---------------------------------------------------------------------------

    test "Transform.setScale: replaces scale and changes nothing else" {
        var t = sample();
        t.setScale(vec(5, 6, 7));
        try expectTransform(t, sample().position, sample().rotation, vec(5, 6, 7));
    }

    test "Transform.setScale: recovers from a zero scale" {
        var t = Transform.init();
        t.setScale(zero_vec3);
        try expectVec3(zero_vec3, t.scale);
        t.setScale(vec(-1, 2, 0.5));
        try expectVec3(vec(-1, 2, 0.5), t.scale);
    }

    // ---------------------------------------------------------------------------
    // Combined behaviour
    // ---------------------------------------------------------------------------

    test "Transform: all operations together stay independent" {
        var t = Transform.init();
        t.translate(vec(1, 2, 3));
        t.rotate(vec(0.1, 0.2, 0.3));
        t.setScale(vec(2, 2, 2));
        t.rescale(vec(1, 2, 3));
        try expectTransform(t, vec(1, 2, 3), vec(0.1, 0.2, 0.3), vec(2, 4, 6));
    }
};
