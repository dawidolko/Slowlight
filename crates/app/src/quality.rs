/*
 * Keeps a frame inside its graphics budget by changing the size of the scene.
 * It goes down after a short run of slow frames and up only when the larger
 * size would clearly still fit, so the picture does not swing between two sizes.
 */

const STEPS: [f64; 7] = [1.0, 0.85, 0.75, 0.65, 0.55, 0.45, 0.35];
const START: usize = 2;
const SLOW_RUN: u32 = 12;
const FAST_RUN: u32 = 240;

#[derive(Debug)]
pub struct Quality {
    fixed: Option<f64>,
    budget: f64,
    step: usize,
    slow: u32,
    fast: u32,
}

impl Quality {
    pub fn new(fixed: Option<f64>, budget: f64) -> Self {
        Self { fixed: fixed.map(|scale| scale.clamp(0.2, 1.0)), budget, step: START, slow: 0, fast: 0 }
    }

    pub fn scale(&self) -> f64 {
        self.fixed.unwrap_or(STEPS[self.step])
    }

    pub fn frame_took(&mut self, milliseconds: f64) {
        if self.fixed.is_some() {
            return;
        }
        if milliseconds > self.budget {
            self.fast = 0;
            self.slow += 1;
            if self.slow >= SLOW_RUN && self.step + 1 < STEPS.len() {
                self.step += 1;
                self.slow = 0;
            }
            return;
        }
        self.slow = self.slow.saturating_sub(1);
        if self.step == 0 {
            return;
        }
        let growth = (STEPS[self.step - 1] / STEPS[self.step]).powi(2);
        if milliseconds * growth < self.budget * 0.5 {
            self.fast += 1;
            if self.fast >= FAST_RUN {
                self.step -= 1;
                self.fast = 0;
            }
        } else {
            self.fast = 0;
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    /* A graphics card whose time grows with the number of pixels. */
    fn settle(cost_at_full_size: f64, budget: f64) -> (Quality, u32) {
        let mut quality = Quality::new(None, budget);
        let mut changes = 0;
        for frame in 0..6000 {
            let before = quality.scale();
            quality.frame_took(cost_at_full_size * quality.scale().powi(2));
            if quality.scale() != before && frame > 3000 {
                changes += 1;
            }
        }
        (quality, changes)
    }

    #[test]
    fn a_slow_card_gets_a_smaller_scene_and_stays_there() {
        let (quality, late_changes) = settle(16.0, 4.0);
        assert!(16.0 * quality.scale().powi(2) <= 4.0);
        assert_eq!(late_changes, 0);
    }

    #[test]
    fn a_fast_card_reaches_full_size() {
        let (quality, _) = settle(1.0, 4.0);
        assert_eq!(quality.scale(), 1.0);
    }

    #[test]
    fn it_never_swings_for_any_card() {
        for tenth in 1..400 {
            let (_, late_changes) = settle(f64::from(tenth) / 10.0, 4.0);
            assert_eq!(late_changes, 0, "cost {tenth}");
        }
    }

    #[test]
    fn one_slow_frame_changes_nothing() {
        let mut quality = Quality::new(None, 4.0);
        let before = quality.scale();
        quality.frame_took(80.0);
        assert_eq!(quality.scale(), before);
    }

    #[test]
    fn a_fixed_scale_is_kept() {
        let mut quality = Quality::new(Some(0.5), 4.0);
        (0..100).for_each(|_| quality.frame_took(90.0));
        assert_eq!(quality.scale(), 0.5);
    }
}
