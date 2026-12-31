/* Colours, type and shapes of the website, brought to egui. The values are those of site/src/styles/global.css. */

use eframe::egui::{
    Color32, Context, CornerRadius, FontData, FontDefinitions, FontFamily, FontId, Margin, Stroke, Style, TextStyle,
    Theme, Vec2, Visuals,
    style::{ScrollStyle, WidgetVisuals},
};
use std::sync::Arc;

pub const ROUND: CornerRadius = CornerRadius::same(4);

#[derive(Clone, Copy)]
pub struct Colours {
    pub page: Color32,
    pub wash: Color32,
    pub ink: Color32,
    pub soft: Color32,
    pub line: Color32,
    pub violet: Color32,
    pub on_violet: Color32,
}

const fn colour(hex: u32) -> Color32 {
    Color32::from_rgb((hex >> 16) as u8, (hex >> 8) as u8, hex as u8)
}

const LIGHT: Colours = Colours {
    page: colour(0xffffff),
    wash: colour(0xf4f2f5),
    ink: colour(0x17141a),
    soft: colour(0x5d5862),
    line: colour(0x8b8492),
    violet: colour(0xa800d1),
    on_violet: colour(0xffffff),
};

const DARK: Colours = Colours {
    page: colour(0x151316),
    wash: colour(0x211e23),
    ink: colour(0xf3f1f4),
    soft: colour(0xb5b0ba),
    line: colour(0x7d7684),
    violet: colour(0xd97bf7),
    on_violet: colour(0x1c0a22),
};

pub fn colours(visuals: &Visuals) -> Colours {
    if visuals.dark_mode { DARK } else { LIGHT }
}

pub fn head(size: f32) -> FontId {
    FontId::new(size, FontFamily::Name("head".into()))
}

pub fn strong(size: f32) -> FontId {
    FontId::new(size, FontFamily::Name("strong".into()))
}

fn fonts() -> FontDefinitions {
    let mut fonts = FontDefinitions::empty();
    let files: [(&str, &'static [u8]); 3] = [
        ("text", include_bytes!("../fonts/atkinson-hyperlegible-next-400.ttf")),
        ("strong", include_bytes!("../fonts/atkinson-hyperlegible-next-600.ttf")),
        ("head", include_bytes!("../fonts/familjen-grotesk-600.ttf")),
    ];
    for (name, bytes) in files {
        fonts.font_data.insert(name.into(), Arc::new(FontData::from_static(bytes)));
        fonts.families.insert(FontFamily::Name(name.into()), vec![name.into(), "text".into()]);
    }
    fonts.families.insert(FontFamily::Proportional, vec!["text".into()]);
    fonts.families.insert(FontFamily::Monospace, vec!["text".into()]);
    fonts
}

fn style(style: &mut Style, c: Colours) {
    style.text_styles = [
        (TextStyle::Heading, head(26.0)),
        (TextStyle::Body, FontId::proportional(15.0)),
        (TextStyle::Button, FontId::proportional(15.0)),
        (TextStyle::Monospace, FontId::proportional(14.0)),
        (TextStyle::Small, FontId::proportional(13.0)),
    ]
    .into();
    style.spacing.item_spacing = Vec2::new(8.0, 8.0);
    style.spacing.button_padding = Vec2::new(12.0, 7.0);
    style.spacing.interact_size = Vec2::new(32.0, 32.0);
    style.spacing.icon_width = 20.0;
    style.spacing.icon_width_inner = 11.0;
    style.spacing.menu_margin = Margin::same(6);
    style.spacing.icon_spacing = 10.0;
    style.spacing.scroll = ScrollStyle {
        bar_width: 10.0,
        floating_width: 7.0,
        floating_allocated_width: 10.0,
        foreground_color: true,
        dormant_background_opacity: 0.0,
        dormant_handle_opacity: 0.5,
        active_handle_opacity: 0.5,
        interact_handle_opacity: 0.8,
        ..ScrollStyle::floating()
    };
    style.animation_time = 0.0;
    style.interaction.selectable_labels = false;

    let visuals = &mut style.visuals;
    visuals.panel_fill = c.page;
    visuals.window_fill = c.page;
    visuals.window_stroke = Stroke::new(1.0, c.line);
    visuals.extreme_bg_color = c.page;
    visuals.faint_bg_color = c.wash;
    visuals.hyperlink_color = c.violet;
    visuals.weak_text_color = Some(c.soft);
    visuals.window_corner_radius = ROUND;
    visuals.menu_corner_radius = ROUND;
    visuals.selection.bg_fill = c.violet;
    visuals.selection.stroke = Stroke::new(1.0, c.on_violet);
    visuals.slider_trailing_fill = true;
    let widget = |fill, edge: Color32, width| WidgetVisuals {
        bg_fill: fill,
        weak_bg_fill: fill,
        bg_stroke: Stroke::new(width, edge),
        corner_radius: ROUND,
        fg_stroke: Stroke::new(1.5, c.ink),
        expansion: 0.0,
    };
    visuals.widgets.noninteractive = widget(c.page, c.line.gamma_multiply(0.5), 1.0);
    visuals.widgets.inactive = widget(c.page, c.line, 1.0);
    visuals.widgets.hovered = widget(c.wash, c.ink, 1.0);
    visuals.widgets.active = widget(c.wash, c.violet, 2.0);
    visuals.widgets.open = widget(c.wash, c.violet, 1.0);
}

pub fn dress(context: &Context) {
    context.set_fonts(fonts());
    context.style_mut_of(Theme::Light, |it| style(it, LIGHT));
    context.style_mut_of(Theme::Dark, |it| style(it, DARK));
}
