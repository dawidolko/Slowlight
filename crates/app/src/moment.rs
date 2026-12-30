/* The time a frame shows: seconds for motion, the hour for light, the angle of the sky for stars. */

use chrono::{Local, Timelike};
use slowlight_scenes::clock::{PERIOD, earth_rotation};

#[derive(Clone, Copy, Debug)]
pub struct Moment {
    pub seconds: f64,
    pub hour: f64,
    pub sidereal: f64,
}

impl Moment {
    /* Motion counts from local midnight, so two screens and a restart show the same picture. */
    pub fn now() -> Self {
        let now = Local::now();
        let today = f64::from(now.num_seconds_from_midnight()) + f64::from(now.nanosecond()) / 1e9;
        let unix = now.timestamp() as f64 + f64::from(now.timestamp_subsec_millis()) / 1e3;
        Self {
            seconds: today.rem_euclid(PERIOD),
            hour: (today / 3600.0).rem_euclid(24.0),
            sidereal: earth_rotation(unix),
        }
    }

    pub fn at_hour(hour: f64) -> Self {
        let now = Self::now();
        let hours_away = hour - now.hour;
        Self { seconds: 600.0, hour, sidereal: now.sidereal + hours_away * std::f64::consts::TAU / 23.934_47 }
    }
}
