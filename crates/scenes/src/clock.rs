/*
 * Time and light. The hour comes from the local clock and nothing else: sunrise
 * and sunset are settings, never a location. web/clock.js holds the same rules.
 */

use std::f64::consts::PI;

pub const PERIOD: f64 = 14_400.0;
pub const FADE: f64 = 12.0;

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Sun {
    pub x: f32,
    pub elevation: f32,
    pub day: f32,
    pub dusk: f32,
    pub night: f32,
}

fn smooth(from: f64, to: f64, x: f64) -> f64 {
    let t = ((x - from) / (to - from)).clamp(0.0, 1.0);
    t * t * (3.0 - 2.0 * t)
}

pub fn sun(hour: f64, sunrise: f64, sunset: f64) -> Sun {
    let length = sunset - sunrise;
    let up = (sunrise..=sunset).contains(&hour);
    let part = if up { (hour - sunrise) / length } else { (hour - sunset).rem_euclid(24.0) / (24.0 - length) };
    let elevation = (PI * part).sin() * if up { 1.0 } else { -1.0 };
    let day = smooth(0.1, 0.5, elevation);
    let night = smooth(0.0, 0.45, -elevation);
    Sun {
        x: -(PI * part).cos() as f32,
        elevation: elevation as f32,
        day: day as f32,
        dusk: (1.0 - day - night) as f32,
        night: night as f32,
    }
}

/* Earth rotation angle in radians (IERS Conventions 2010, 5.15), so stars turn at the real speed. */
pub fn earth_rotation(unix_seconds: f64) -> f64 {
    let days = unix_seconds / 86_400.0 - 10_957.5;
    (0.779_057_273_264 + 1.002_737_811_911_354_5 * days).rem_euclid(1.0) * 2.0 * PI
}

/* The share of the first frame of the next round while the shader clock wraps. */
pub fn wrap_blend(seconds: f64) -> f64 {
    ((seconds - PERIOD + FADE) / FADE).max(0.0)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn weights_always_add_up_to_one() {
        for step in 0..=2400 {
            let sun = sun(f64::from(step) / 100.0, 6.5, 20.0);
            assert!((sun.day + sun.dusk + sun.night - 1.0).abs() < 1e-5);
            assert!(sun.dusk >= -1e-6);
        }
    }

    #[test]
    fn the_light_has_no_jumps() {
        let mut last = sun(0.0, 6.5, 20.0);
        for step in 1..=2400 {
            let next = sun(f64::from(step) / 100.0, 6.5, 20.0);
            assert!((next.elevation - last.elevation).abs() < 0.01);
            assert!((next.day - last.day).abs() < 0.02);
            last = next;
        }
    }

    #[test]
    fn a_sidereal_day_is_a_full_turn() {
        let begin = earth_rotation(1_800_000_000.0);
        let end = earth_rotation(1_800_000_000.0 + 86_164.090_5);
        let apart = (end - begin + PI).rem_euclid(2.0 * PI) - PI;
        assert!(apart.abs() < 1e-4, "{apart}");
    }

    #[test]
    fn the_wrap_starts_and_ends_softly() {
        assert_eq!(wrap_blend(PERIOD - FADE), 0.0);
        assert!((wrap_blend(PERIOD) - 1.0).abs() < 1e-9);
        assert_eq!(wrap_blend(100.0), 0.0);
    }
}
