/* How much of a screen is hidden by windows, as the exact area of their union. */

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Rect {
    pub left: f64,
    pub top: f64,
    pub right: f64,
    pub bottom: f64,
}

impl Rect {
    pub fn new(left: f64, top: f64, width: f64, height: f64) -> Self {
        Self { left, top, right: left + width, bottom: top + height }
    }

    pub fn area(&self) -> f64 {
        (self.right - self.left).max(0.0) * (self.bottom - self.top).max(0.0)
    }

    pub fn overlap(&self, other: &Self) -> Self {
        Self {
            left: self.left.max(other.left),
            top: self.top.max(other.top),
            right: self.right.min(other.right),
            bottom: self.bottom.min(other.bottom),
        }
    }
}

pub fn share(area: Rect, windows: &[Rect]) -> f64 {
    if area.area() <= 0.0 {
        return 0.0;
    }
    let inside: Vec<Rect> =
        windows.iter().map(|window| window.overlap(&area)).filter(|part| part.area() > 0.0).collect();
    let mut edges: Vec<f64> = inside.iter().flat_map(|part| [part.left, part.right]).collect();
    edges.sort_by(f64::total_cmp);
    edges.dedup();
    let mut covered = 0.0;
    for pair in edges.windows(2) {
        let mut spans: Vec<(f64, f64)> = inside
            .iter()
            .filter(|part| part.left <= pair[0] && part.right >= pair[1])
            .map(|part| (part.top, part.bottom))
            .collect();
        spans.sort_by(|a, b| a.0.total_cmp(&b.0));
        let mut reached = f64::NEG_INFINITY;
        let mut height = 0.0;
        for (top, bottom) in spans {
            height += (bottom - top.max(reached)).max(0.0);
            reached = reached.max(bottom);
        }
        covered += height * (pair[1] - pair[0]);
    }
    covered / area.area()
}

#[cfg(test)]
mod tests {
    use super::*;

    const SCREEN: Rect = Rect { left: 0.0, top: 0.0, right: 1000.0, bottom: 500.0 };

    #[test]
    fn an_empty_desktop_is_open() {
        assert_eq!(share(SCREEN, &[]), 0.0);
    }

    #[test]
    fn a_maximised_window_covers_everything() {
        assert_eq!(share(SCREEN, &[Rect::new(-8.0, -8.0, 1016.0, 516.0)]), 1.0);
    }

    #[test]
    fn two_halves_make_a_whole() {
        let halves = [Rect::new(0.0, 0.0, 500.0, 500.0), Rect::new(500.0, 0.0, 500.0, 500.0)];
        assert_eq!(share(SCREEN, &halves), 1.0);
    }

    #[test]
    fn an_overlap_counts_once() {
        let two = [Rect::new(0.0, 0.0, 400.0, 500.0), Rect::new(200.0, 0.0, 400.0, 500.0)];
        assert!((share(SCREEN, &two) - 0.6).abs() < 1e-9);
    }

    #[test]
    fn a_window_on_the_next_screen_does_not_count() {
        assert_eq!(share(SCREEN, &[Rect::new(1000.0, 0.0, 1000.0, 500.0)]), 0.0);
    }
}
