/* The few controls the window draws by itself, each with a name and a state for screen readers. */

use crate::look::{Colours, ROUND, colours, head, strong};
use eframe::egui::{
    Align2, Button, Color32, FontId, Frame, Margin, Rect, Response, RichText, Role, Sense, Stroke, StrokeKind, TextWrapMode, Ui, Vec2,
    WidgetInfo, pos2, vec2,
};
use slowlight_scenes::Palette;

const FOCUS: f32 = 3.0;

/* The outline that shows where the keyboard is. egui marks it too weakly for our colours. */
fn focus(ui: &Ui, response: &Response, c: Colours) {
    if response.has_focus() {
        ui.painter().rect_stroke(response.rect.expand(2.0), ROUND, Stroke::new(FOCUS, c.violet), StrokeKind::Outside);
        response.scroll_to_me(None);
    }
}

pub fn title(ui: &mut Ui, text: &str) {
    let ink = colours(ui.visuals()).ink;
    let response = ui.label(RichText::new(text).font(head(19.0)).color(ink));
    response.widget_info(|| WidgetInfo::labeled(Role::Heading, true, text));
}

pub fn note(ui: &mut Ui, text: &str) {
    let soft = colours(ui.visuals()).soft;
    ui.label(RichText::new(text).size(13.5).color(soft));
}

/* One of several: the chosen one has a violet edge and heavier type, as on the website. */
pub fn chip(ui: &mut Ui, chosen: bool, text: &str) -> Response {
    let c = colours(ui.visuals());
    let font = if chosen { strong(14.5) } else { FontId::proportional(14.5) };
    let edge = if chosen { Stroke::new(2.0, c.violet) } else { Stroke::new(1.0, c.line) };
    let button = Button::new(RichText::new(text).font(font).color(c.ink)).fill(c.page).stroke(edge);
    let response = ui.add(button.wrap_mode(TextWrapMode::Extend));
    response.widget_info(|| WidgetInfo::selected(Role::RadioButton, true, chosen, text));
    focus(ui, &response, c);
    response
}

/* A page in the bar: the open one is underlined. */
pub fn tab(ui: &mut Ui, open: bool, text: &str) -> Response {
    let c = colours(ui.visuals());
    let galley = ui.painter().layout_no_wrap(text.into(), strong(15.0), c.ink);
    let (rect, response) = ui.allocate_exact_size(galley.size() + vec2(16.0, 16.0), Sense::click());
    ui.painter().galley(rect.min + vec2(8.0, 8.0), galley, c.ink);
    if open || response.hovered() {
        let line =
            Rect::from_min_max(pos2(rect.left() + 8.0, rect.bottom() - 5.0), rect.right_bottom() - vec2(8.0, 2.0));
        ui.painter().rect_filled(line, 0, if open { c.violet } else { c.line });
    }
    response.widget_info(|| WidgetInfo::selected(Role::Tab, true, open, text));
    focus(ui, &response, c);
    response
}

pub fn main_button(ui: &mut Ui, text: &str) -> Response {
    let c = colours(ui.visuals());
    let words = RichText::new(text).font(strong(15.5)).color(c.on_violet);
    let size = vec2(ui.available_width(), 42.0);
    let response = ui.add(Button::new(words).fill(c.violet).stroke(Stroke::NONE).min_size(size));
    focus(ui, &response, c);
    response
}

pub fn plain_button(ui: &mut Ui, text: &str) -> Response {
    let c = colours(ui.visuals());
    let response = ui.button(RichText::new(text).font(strong(14.5)).color(c.ink));
    focus(ui, &response, c);
    response
}

/* A row with the six colours of the day and the name. */
pub fn palette(ui: &mut Ui, chosen: bool, palette: &Palette) -> Response {
    let c = colours(ui.visuals());
    let (rect, response) = ui.allocate_exact_size(vec2(ui.available_width(), 36.0), Sense::click());
    let painter = ui.painter();
    painter.rect_filled(rect, ROUND, if response.hovered() { c.wash } else { c.page });
    let edge = if chosen { Stroke::new(2.0, c.violet) } else { Stroke::new(1.0, c.line) };
    painter.rect_stroke(rect, ROUND, edge, StrokeKind::Inside);
    let part = Vec2::new(17.0, 20.0);
    for (i, colour) in palette.day.iter().enumerate() {
        let at = pos2(rect.left() + 9.0 + i as f32 * part.x, rect.center().y - part.y / 2.0);
        let [_, r, g, b] = colour.0.to_be_bytes();
        painter.rect_filled(Rect::from_min_size(at, part), 0, Color32::from_rgb(r, g, b));
    }
    let strip =
        Rect::from_min_size(pos2(rect.left() + 9.0, rect.center().y - part.y / 2.0), vec2(part.x * 6.0, part.y));
    painter.rect_stroke(strip, 0, Stroke::new(1.0, c.line), StrokeKind::Outside);
    let font = if chosen { strong(14.5) } else { FontId::proportional(14.5) };
    painter.text(pos2(strip.right() + 12.0, rect.center().y), Align2::LEFT_CENTER, &palette.title, font, c.ink);
    response.widget_info(|| WidgetInfo::selected(Role::RadioButton, true, chosen, &palette.title));
    focus(ui, &response, c);
    response
}

/* A setting to tick, or one of several with `round`, and a line that explains it. */
pub fn choice(ui: &mut Ui, round: bool, mut on: bool, text: &str, more: Option<&str>) -> Response {
    let c = colours(ui.visuals());
    let words = RichText::new(text).size(15.5).color(c.ink);
    let response = if round { ui.radio(on, words) } else { ui.checkbox(&mut on, words) };
    focus(ui, &response, c);
    if let Some(more) = more {
        ui.add_space(-6.0);
        Frame::new().inner_margin(Margin { left: 30, ..Margin::ZERO }).show(ui, |ui| note(ui, more));
    }
    response
}
