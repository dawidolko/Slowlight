/* Decides whether to draw. Every reason to stop is here, in one function. */

use crate::config::{Config, OnBattery};

#[derive(Clone, Copy, Debug, Default)]
pub struct Situation {
    pub covered: bool,
    pub locked: bool,
    pub battery: bool,
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub enum Mode {
    /* Motion at this many frames a second. */
    Run(u32),
    /* One frame a minute, so that the light still follows the hour. */
    Still,
    /* Nothing at all: no frame, no work for the graphics card. */
    Stop,
}

pub fn mode(config: &Config, wallpaper_fps: u32, now: Situation) -> Mode {
    let fps = config.fps.min(wallpaper_fps).max(1);
    if now.locked || (now.covered && config.pause_when_covered) {
        return Mode::Stop;
    }
    if config.paused || config.still {
        return Mode::Still;
    }
    match (now.battery, config.on_battery) {
        (true, OnBattery::Still) => Mode::Still,
        (true, OnBattery::Slow) => Mode::Run((fps / 2).max(1)),
        _ => Mode::Run(fps),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn it_runs_at_the_lower_of_two_limits() {
        let config = Config { fps: 30, ..Config::default() };
        assert_eq!(mode(&config, 24, Situation::default()), Mode::Run(24));
        assert_eq!(mode(&Config { fps: 10, ..config }, 24, Situation::default()), Mode::Run(10));
    }

    #[test]
    fn a_covered_screen_stops_unless_told_otherwise() {
        let covered = Situation { covered: true, ..Default::default() };
        assert_eq!(mode(&Config::default(), 24, covered), Mode::Stop);
        let stubborn = Config { pause_when_covered: false, ..Config::default() };
        assert_eq!(mode(&stubborn, 24, covered), Mode::Run(24));
    }

    #[test]
    fn a_locked_screen_always_stops() {
        let locked = Situation { locked: true, ..Default::default() };
        let config = Config { pause_when_covered: false, on_battery: OnBattery::Run, ..Config::default() };
        assert_eq!(mode(&config, 24, locked), Mode::Stop);
    }

    #[test]
    fn battery_follows_the_setting() {
        let battery = Situation { battery: true, ..Default::default() };
        let with = |on_battery| mode(&Config { on_battery, ..Config::default() }, 24, battery);
        assert_eq!(with(OnBattery::Still), Mode::Still);
        assert_eq!(with(OnBattery::Slow), Mode::Run(12));
        assert_eq!(with(OnBattery::Run), Mode::Run(24));
    }
}
