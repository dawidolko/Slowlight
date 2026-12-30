/* Six colours for day, dusk and night, mixed in OKLab by the height of the sun. */

use crate::Sun;
use serde::{Deserialize, Serialize};

pub const COLOURS: usize = 6;
pub type Tones = [[f32; 3]; COLOURS];

#[derive(Clone, Debug, Deserialize, Serialize)]
#[serde(deny_unknown_fields)]
pub struct Palette {
    pub id: String,
    pub title: String,
    pub day: [Colour; COLOURS],
    pub dusk: [Colour; COLOURS],
    pub night: [Colour; COLOURS],
}

#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Colour(pub u32);

impl<'de> Deserialize<'de> for Colour {
    fn deserialize<D: serde::Deserializer<'de>>(source: D) -> Result<Self, D::Error> {
        let text = String::deserialize(source)?;
        text.strip_prefix('#')
            .filter(|digits| digits.len() == 6)
            .and_then(|digits| u32::from_str_radix(digits, 16).ok())
            .map(Colour)
            .ok_or_else(|| serde::de::Error::custom(format!("{text:?} is not a colour like \"#a1b2c3\"")))
    }
}

impl Serialize for Colour {
    fn serialize<S: serde::Serializer>(&self, target: S) -> Result<S::Ok, S::Error> {
        target.collect_str(&format_args!("#{:06x}", self.0))
    }
}

impl Colour {
    fn linear(self) -> [f32; 3] {
        [16, 8, 0].map(|shift| {
            let c = ((self.0 >> shift) & 255) as f32 / 255.0;
            if c <= 0.04045 { c / 12.92 } else { ((c + 0.055) / 1.055).powf(2.4) }
        })
    }
}

fn to_lab([r, g, b]: [f32; 3]) -> [f32; 3] {
    let l = (0.412_221_46 * r + 0.536_332_55 * g + 0.051_445_995 * b).cbrt();
    let m = (0.211_903_5 * r + 0.680_699_5 * g + 0.107_396_96 * b).cbrt();
    let s = (0.088_302_46 * r + 0.281_718_85 * g + 0.629_978_7 * b).cbrt();
    [
        0.210_454_26 * l + 0.793_617_8 * m - 0.004_072_047 * s,
        1.977_998_5 * l - 2.428_592_2 * m + 0.450_593_7 * s,
        0.025_904_037 * l + 0.782_771_77 * m - 0.808_675_77 * s,
    ]
}

fn from_lab([lightness, a, b]: [f32; 3]) -> [f32; 3] {
    let l = (lightness + 0.396_337_78 * a + 0.215_803_76 * b).powi(3);
    let m = (lightness - 0.105_561_346 * a - 0.063_854_17 * b).powi(3);
    let s = (lightness - 0.089_484_18 * a - 1.291_485_5 * b).powi(3);
    [
        4.076_741_7 * l - 3.307_711_6 * m + 0.230_969_93 * s,
        -1.268_438 * l + 2.609_757_4 * m - 0.341_319_4 * s,
        -0.004_196_086_3 * l - 0.703_418_6 * m + 1.707_614_7 * s,
    ]
    .map(|c| c.max(0.0))
}

impl Palette {
    pub fn tones(&self, sun: &Sun) -> Tones {
        std::array::from_fn(|i| {
            let day = to_lab(self.day[i].linear());
            let dusk = to_lab(self.dusk[i].linear());
            let night = to_lab(self.night[i].linear());
            from_lab(std::array::from_fn(|k| day[k] * sun.day + dusk[k] * sun.dusk + night[k] * sun.night))
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::clock::sun;

    #[test]
    fn oklab_goes_there_and_back() {
        for colour in [0x000000, 0xffffff, 0xe9b678, 0x040a17, 0xff2f78] {
            let linear = Colour(colour).linear();
            let back = from_lab(to_lab(linear));
            for k in 0..3 {
                assert!((linear[k] - back[k]).abs() < 2e-3, "{colour:06x}");
            }
        }
    }

    #[test]
    fn noon_and_midnight_are_the_pure_colours() {
        let palette = &crate::built_in()[0].palettes[0];
        let noon = palette.tones(&sun(13.25, 6.5, 20.0));
        let midnight = palette.tones(&sun(1.25, 6.5, 20.0));
        for i in 0..COLOURS {
            for k in 0..3 {
                assert!((noon[i][k] - palette.day[i].linear()[k]).abs() < 2e-3);
                assert!((midnight[i][k] - palette.night[i].linear()[k]).abs() < 2e-3);
            }
        }
    }

    #[test]
    fn a_wrong_colour_is_named() {
        let wrong = toml::from_str::<toml::Table>("c = \"#12\"").unwrap();
        let message = Colour::deserialize(wrong["c"].clone()).unwrap_err().to_string();
        assert!(message.contains("#12"), "{message}");
    }
}
