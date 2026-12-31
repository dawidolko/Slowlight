/*
 * The window: pictures to choose from, the colours and the screen, and a page
 * of settings. It keeps nothing of its own. What it shows is read from
 * config.toml, and what a click changes is written there.
 */

use crate::{
    desk::Desk,
    look::{ROUND, colours, dress, head, strong},
    scenes::{self, Scene},
    widgets::{chip, choice, main_button, note, palette, plain_button, tab, title},
    words::{Words, words},
};
use chrono::Timelike;
use eframe::egui::{
    self, Align2, CentralPanel, Color32, ColorImage, ComboBox, Context, FontId, Frame, Image, Layout, Margin, Panel,
    Rect, RichText, Role, ScrollArea, Sense, Slider, Stroke, StrokeKind, TextureHandle, TextureOptions, Ui,
    ViewportCommand, WidgetInfo, pos2, vec2,
};
use slowlight_settings::{
    config::{self, Config, Language, OnBattery},
    control,
};
use std::{
    fs,
    sync::{
        Arc,
        mpsc::{self, Receiver, Sender},
    },
    thread,
    time::{Duration, SystemTime},
};

const LOOK_AROUND: Duration = Duration::from_secs(1);
const CARD: f32 = 210.0;
const GAP: f32 = 18.0;

#[derive(Clone, Copy, PartialEq)]
pub enum Page {
    Wallpapers,
    Settings,
}

type Subject = (String, String, u32);

enum Answer {
    Picture(Subject, Result<ColorImage, String>),
    Screens(Vec<String>),
    Done(Result<(), String>),
    Seen { running: bool, called: bool },
}

/* Hours on the sliders. They are written to the file when the hand lets go. */
struct Hours {
    fixed: f64,
    sunrise: f64,
    sunset: f64,
}

pub struct Gallery {
    pub page: Page,
    desk: Arc<dyn Desk>,
    config: Config,
    written: Option<SystemTime>,
    running: bool,
    autostart: bool,
    screens: Vec<String>,
    scenes: Vec<Scene>,
    chosen: usize,
    colours: usize,
    screen: Option<String>,
    mood: String,
    hours: Hours,
    drawn: Option<(Subject, TextureHandle)>,
    asked: Option<Subject>,
    busy: bool,
    problem: Option<String>,
    sender: Sender<Answer>,
    receiver: Receiver<Answer>,
}

pub fn clock(hour: f64) -> String {
    let minutes = (hour * 60.0).round() as u32 % 1440;
    format!("{:02}:{:02}", minutes / 60, minutes % 60)
}

fn now() -> f64 {
    let now = chrono::Local::now();
    f64::from(now.hour()) + f64::from(now.minute()) / 60.0
}

fn written() -> Option<SystemTime> {
    fs::metadata(config::file()).and_then(|about| about.modified()).ok()
}

fn quoted(text: &str) -> String {
    toml::Value::from(text).to_string()
}

fn hours(config: &Config) -> Hours {
    let (sunrise, sunset) = config.daylight().unwrap_or((6.5, 20.0));
    Hours { fixed: config.fixed_hour().unwrap_or(18.5), sunrise, sunset }
}

impl Gallery {
    pub fn new(context: &Context, desk: Arc<dyn Desk>) -> Self {
        dress(context);
        let (config, problem) = match Config::load(&config::file()) {
            Ok(config) => (config, None),
            Err(problem) => (Config::default(), Some(problem)),
        };
        let (sender, receiver) = mpsc::channel();
        let mut gallery = Self {
            page: Page::Wallpapers,
            running: desk.running(),
            autostart: desk.autostart(),
            desk,
            hours: hours(&config),
            config,
            written: written(),
            screens: Vec::new(),
            scenes: scenes::all(),
            chosen: 0,
            colours: 0,
            screen: None,
            mood: "all".into(),
            drawn: None,
            asked: None,
            busy: false,
            problem,
            sender,
            receiver,
        };
        gallery.show_current();
        gallery.watch(context);
        gallery.work(context, |desk| Answer::Screens(desk.screens().unwrap_or_default()));
        gallery
    }

    fn work(&self, context: &Context, job: impl FnOnce(&dyn Desk) -> Answer + Send + 'static) {
        let (desk, sender, context) = (self.desk.clone(), self.sender.clone(), context.clone());
        thread::spawn(move || {
            let _ = sender.send(job(&*desk));
            context.request_repaint();
        });
    }

    /*
     * Looks at the settings file, the program and the clock, and wakes the
     * window only when one of them has changed. An untouched window draws nothing.
     */
    fn watch(&self, context: &Context) {
        let (desk, sender, context) = (self.desk.clone(), self.sender.clone(), context.clone());
        thread::spawn(move || {
            let mut before = None;
            loop {
                thread::sleep(LOOK_AROUND);
                let running = desk.running();
                let called = control::asked("show");
                let state = Some((written(), running, (now() * 4.0) as u32));
                if called || state != before {
                    before = state;
                    if sender.send(Answer::Seen { running, called }).is_err() {
                        return;
                    }
                    context.request_repaint();
                }
            }
        });
    }

    /* What the chosen screen shows now, as places in the lists. */
    fn current(&self) -> Option<(usize, usize)> {
        let hours = chrono::Local::now().timestamp().max(0) as u64 / 3600;
        let (wallpaper, palette) = self.config.choice(self.screen.as_deref().unwrap_or(""), hours);
        let at = self.scenes.iter().position(|scene| scene.wallpaper.id == wallpaper)?;
        let palettes = &self.scenes[at].wallpaper.palettes;
        Some((at, palettes.iter().position(|it| it.id == palette).unwrap_or(0)))
    }

    fn show_current(&mut self) {
        (self.chosen, self.colours) = self.current().unwrap_or((0, 0));
    }

    fn save(&mut self, settings: &[(&str, String)]) {
        self.after(config::save(settings));
    }

    fn after(&mut self, result: Result<(), String>) {
        self.problem = result.err();
        self.read();
    }

    fn read(&mut self) {
        self.written = written();
        match Config::load(&config::file()) {
            Ok(config) => {
                self.hours = hours(&config);
                self.config = config;
            }
            Err(problem) => self.problem = Some(problem),
        }
    }

    fn listen(&mut self, context: &Context) {
        while let Ok(answer) = self.receiver.try_recv() {
            match answer {
                Answer::Picture(subject, Ok(image)) => {
                    let texture = context.load_texture("preview", image, TextureOptions::LINEAR);
                    self.drawn = Some((subject, texture));
                    self.busy = false;
                }
                Answer::Picture(_, Err(problem)) => {
                    self.problem = Some(problem);
                    self.busy = false;
                }
                Answer::Screens(screens) => self.screens = screens,
                Answer::Done(result) => {
                    self.problem = result.err();
                    self.running = self.desk.running();
                }
                Answer::Seen { running, called } => {
                    self.running = running;
                    if written() != self.written {
                        self.read();
                    }
                    if called {
                        context.send_viewport_cmd(ViewportCommand::Minimized(false));
                        context.send_viewport_cmd(ViewportCommand::Focus);
                    }
                }
            }
        }
    }

    /* A new picture is drawn by the program itself, one at a time, when wallpaper, colours or quarter of an hour change. */
    fn preview(&mut self, context: &Context) {
        let wallpaper = &self.scenes[self.chosen].wallpaper;
        let quarter = (self.config.fixed_hour().unwrap_or_else(now) * 4.0) as u32;
        let subject = (wallpaper.id.clone(), wallpaper.palettes[self.colours].id.clone(), quarter);
        if self.busy || self.asked.as_ref() == Some(&subject) {
            return;
        }
        self.busy = true;
        self.asked = Some(subject.clone());
        self.work(context, move |desk| {
            let picture = desk.picture(&subject.0, &subject.1, f64::from(subject.2) / 4.0);
            Answer::Picture(subject, picture)
        });
    }

    fn pause(&mut self) {
        let next = !self.config.paused;
        self.save(&[("paused", next.to_string())]);
    }

    fn start(&mut self, context: &Context) {
        self.work(context, |desk| Answer::Done(desk.start()));
    }

    /* Every screen means every screen: a wallpaper that one of them had for itself gives way. */
    fn use_chosen(&mut self, context: &Context) {
        let wallpaper = &self.scenes[self.chosen].wallpaper;
        let (id, colours) = (wallpaper.id.clone(), wallpaper.palettes[self.colours].id.clone());
        let result = match &self.screen {
            Some(screen) => config::save_screen(screen, Some((&id, &colours))),
            None => {
                self.config.screens.iter().try_for_each(|own| config::save_screen(&own.name, None)).and_then(|()| {
                    config::save(&[
                        ("wallpaper", quoted(&id)),
                        ("palette", quoted(&colours)),
                        ("playlist", "[]".into()),
                    ])
                })
            }
        };
        self.after(result);
        if !self.running && self.problem.is_none() {
            self.start(context);
        }
    }

    pub fn draw(&mut self, ui: &mut Ui) {
        let context = ui.ctx().clone();
        self.listen(&context);
        let t = words(self.config.language);
        let c = colours(ui.visuals());
        let bar = Frame::new().fill(c.wash).inner_margin(Margin::symmetric(20, 8));
        Panel::top("bar").frame(bar).show(ui, |ui| self.bar(ui, t));
        if let Some(problem) = self.problem.clone() {
            let frame = Frame::new().fill(c.page).inner_margin(Margin::symmetric(20, 10));
            Panel::top("problem").frame(frame).show(ui, |ui| {
                ui.label(RichText::new(problem).font(strong(14.5)).color(c.ink));
            });
        }
        let page = Frame::new().fill(c.page);
        match self.page {
            Page::Wallpapers => {
                self.preview(&context);
                let side = Frame::new().fill(c.wash).inner_margin(Margin::same(20));
                let width = (ui.available_width() * 0.4).clamp(270.0, 348.0);
                Panel::right("chosen").frame(side).resizable(false).exact_size(width).show(ui, |ui| {
                    ScrollArea::vertical().auto_shrink(false).show(ui, |ui| self.chosen(ui, t));
                });
                CentralPanel::default().frame(page).show(ui, |ui| self.pictures(ui, t));
            }
            Page::Settings => {
                CentralPanel::default().frame(page).show(ui, |ui| {
                    ScrollArea::vertical().auto_shrink(false).show(ui, |ui| self.settings(ui, t));
                });
            }
        }
    }

    fn bar(&mut self, ui: &mut Ui, t: &Words) {
        let c = colours(ui.visuals());
        ui.horizontal(|ui| {
            ui.label(RichText::new("Slowlight").font(head(21.0)).color(c.ink));
            ui.add_space(12.0);
            if tab(ui, self.page == Page::Wallpapers, &t.wallpapers).clicked() {
                self.page = Page::Wallpapers;
            }
            if tab(ui, self.page == Page::Settings, &t.settings).clicked() {
                self.page = Page::Settings;
            }
            ui.with_layout(Layout::right_to_left(egui::Align::Center), |ui| {
                let (state, dot) = match (self.running, self.config.paused) {
                    (false, _) => (&t.not_running, None),
                    (true, true) => (&t.resting, Some(c.line)),
                    (true, false) => (&t.running, Some(c.violet)),
                };
                if !self.running {
                    if plain_button(ui, &t.start).clicked() {
                        let context = ui.ctx().clone();
                        self.start(&context);
                    }
                } else if plain_button(ui, if self.config.paused { &t.resume } else { &t.pause }).clicked() {
                    self.pause();
                }
                ui.add_space(4.0);
                ui.label(RichText::new(state).color(c.soft));
                let (rect, _) = ui.allocate_exact_size(vec2(10.0, 10.0), Sense::hover());
                match dot {
                    Some(colour) => ui.painter().circle_filled(rect.center(), 5.0, colour),
                    None => ui.painter().circle_stroke(rect.center(), 4.0, Stroke::new(1.5, c.soft)),
                };
            });
        });
    }

    fn pictures(&mut self, ui: &mut Ui, t: &Words) {
        ScrollArea::vertical().auto_shrink(false).show(ui, |ui| {
            Frame::new().inner_margin(Margin::symmetric(20, 18)).show(ui, |ui| {
                let own = self.scenes.iter().any(|scene| scene.moods[0] == "own");
                let moods = ["all", "nature", "sky", "water", "city", "abstract", "minimal", "own"];
                ui.horizontal_wrapped(|ui| {
                    for mood in moods.iter().filter(|mood| **mood != "own" || own) {
                        if chip(ui, self.mood == *mood, t.mood(mood)).clicked() {
                            self.mood = (*mood).into();
                        }
                    }
                });
                ui.add_space(10.0);
                let shown: Vec<usize> = (0..self.scenes.len())
                    .filter(|i| self.mood == "all" || self.scenes[*i].moods.contains(&self.mood))
                    .collect();
                let columns = (((ui.available_width() + GAP) / (CARD + GAP)) as usize).max(2);
                let width = (ui.available_width() - GAP * (columns - 1) as f32) / columns as f32;
                let current = self.current().filter(|_| self.running).map(|(at, _)| at);
                for row in shown.chunks(columns) {
                    ui.horizontal_top(|ui| {
                        ui.spacing_mut().item_spacing.x = GAP;
                        for &i in row {
                            self.card(ui, t, i, width, current == Some(i));
                        }
                    });
                    ui.add_space(8.0);
                }
            });
        });
    }

    fn card(&mut self, ui: &mut Ui, t: &Words, i: usize, width: f32, in_use: bool) {
        let c = colours(ui.visuals());
        let chosen = self.chosen == i;
        let (rect, response) = ui.allocate_exact_size(vec2(width, width * 0.5625 + 32.0), Sense::click());
        if response.clicked() {
            self.chosen = i;
            self.colours = self.current().filter(|(at, _)| *at == i).map_or(0, |(_, colours)| colours);
        }
        let scene = &mut self.scenes[i];
        let name = scene.wallpaper.title.clone();
        let label = if in_use { format!("{name}, {}", t.in_use) } else { name.clone() };
        response.widget_info(|| WidgetInfo::selected(Role::RadioButton, true, chosen, &label));
        if !ui.is_rect_visible(rect) {
            return;
        }
        let picture = Rect::from_min_size(rect.min, vec2(width, width * 0.5625));
        let texture = scene.texture(ui.ctx()).map(|texture| (texture.id(), texture.resolution_vec2()));
        match texture {
            Some(texture) => Image::from_texture(texture).corner_radius(ROUND).paint_at(ui, picture),
            None => _ = ui.painter().rect_filled(picture, ROUND, c.wash),
        }
        let painter = ui.painter();
        let edge = match (response.has_focus(), chosen, response.hovered()) {
            (true, ..) => Some(Stroke::new(4.0, c.violet)),
            (_, true, _) => Some(Stroke::new(3.0, c.violet)),
            (.., true) => Some(Stroke::new(2.0, c.ink)),
            _ => None,
        };
        if let Some(edge) = edge {
            painter.rect_stroke(picture.expand(2.0), ROUND, edge, StrokeKind::Outside);
        }
        if response.gained_focus() {
            response.scroll_to_me(None);
        }
        let below = pos2(rect.left(), picture.bottom() + 9.0);
        painter.text(below, Align2::LEFT_TOP, name, head(16.5), c.ink);
        if in_use && width < CARD {
            painter.circle_filled(pos2(rect.right() - 6.0, below.y + 11.0), 5.0, c.violet);
        } else if in_use {
            painter.text(pos2(rect.right(), below.y + 2.0), Align2::RIGHT_TOP, &t.in_use, strong(13.0), c.violet);
        }
    }

    fn chosen(&mut self, ui: &mut Ui, t: &Words) {
        let c = colours(ui.visuals());
        let context = ui.ctx().clone();
        let scene = &mut self.scenes[self.chosen];
        let id = scene.wallpaper.id.clone();
        let small = scene.texture(&context).map(|texture| (texture.id(), texture.resolution_vec2()));
        let size = vec2(ui.available_width(), ui.available_width() * 0.5625);
        let (rect, response) = ui.allocate_exact_size(size, Sense::hover());
        let wanted = scene.wallpaper.palettes[self.colours].id.clone();
        let fresh = self.drawn.as_ref().filter(|((drawn, colours, _), _)| *drawn == id && *colours == wanted);
        let shown = fresh.map(|(_, texture)| (texture.id(), texture.resolution_vec2()));
        match shown.or(small) {
            Some(texture) => Image::from_texture(texture).corner_radius(ROUND).paint_at(ui, rect),
            None => _ = ui.painter().rect_filled(rect, ROUND, c.page),
        }
        let summary = scene.summary(self.config.language).to_string();
        response.widget_info(|| WidgetInfo::labeled(Role::Image, true, &summary));
        if shown.is_none() && self.busy {
            let place = Rect::from_min_size(rect.left_bottom() + vec2(8.0, -34.0), vec2(170.0, 26.0));
            ui.painter().rect_filled(place, ROUND, Color32::from_black_alpha(200));
            let font = FontId::proportional(13.5);
            ui.painter().text(place.center(), Align2::CENTER_CENTER, &t.drawing, font, Color32::WHITE);
        }
        ui.add_space(4.0);
        let name = scene.wallpaper.title.clone();
        let heading = ui.label(RichText::new(&name).font(head(26.0)).color(c.ink));
        heading.widget_info(|| WidgetInfo::labeled(Role::Heading, true, &name));
        ui.label(RichText::new(summary).color(c.soft));
        ui.add_space(8.0);

        title(ui, &t.colours);
        for (i, colours) in scene.wallpaper.palettes.iter().enumerate() {
            if palette(ui, self.colours == i, colours).clicked() {
                self.colours = i;
            }
        }
        if self.screens.len() > 1 {
            ui.add_space(8.0);
            title(ui, &t.screen);
            let before = self.screen.clone();
            let shown = before.clone().unwrap_or_else(|| t.every_screen.clone());
            let list = ComboBox::from_id_salt("screen").width(ui.available_width()).selected_text(shown);
            let list = list.show_ui(ui, |ui| {
                ui.selectable_value(&mut self.screen, None, &t.every_screen);
                for screen in &self.screens {
                    ui.selectable_value(&mut self.screen, Some(screen.clone()), screen);
                }
            });
            list.response.accessible_name(&t.screen);
            if self.screen != before {
                self.show_current();
            }
        }
        ui.add_space(12.0);
        let alone = self.screen.is_some() || self.config.screens.is_empty();
        if self.running && alone && self.current() == Some((self.chosen, self.colours)) {
            let (rect, response) = ui.allocate_exact_size(vec2(ui.available_width(), 42.0), Sense::hover());
            ui.painter().rect_stroke(rect, ROUND, Stroke::new(1.0, c.line), StrokeKind::Inside);
            ui.painter().text(rect.center(), Align2::CENTER_CENTER, &t.in_use, strong(15.5), c.ink);
            response.widget_info(|| WidgetInfo::labeled(Role::Label, true, &t.in_use));
        } else if main_button(ui, &t.use_it).clicked() {
            self.use_chosen(&context);
        }
    }

    fn settings(&mut self, ui: &mut Ui, t: &Words) {
        let context = ui.ctx().clone();
        Frame::new().inner_margin(Margin::symmetric(20, 18)).show(ui, |ui| {
            let narrow = ui.available_width() < 760.0;
            ui.set_max_width(if narrow { 560.0 } else { 1000.0 });
            if narrow {
                self.light(ui, t);
                ui.add_space(20.0);
                self.rest(ui, t);
                ui.add_space(20.0);
                self.computer(ui, t, &context);
            } else {
                ui.columns(2, |sides| {
                    self.light(&mut sides[0], t);
                    sides[0].add_space(20.0);
                    self.computer(&mut sides[0], t, &context);
                    self.rest(&mut sides[1], t);
                });
            }
        });
    }

    fn light(&mut self, ui: &mut Ui, t: &Words) {
        title(ui, &t.light);
        let follows = self.config.fixed_hour().is_none();
        if choice(ui, false, follows, &t.follow, Some(&t.follow_note)).changed() {
            let next = if follows { clock(self.hours.fixed) } else { String::new() };
            self.save(&[("hour", quoted(&next))]);
        }
        ui.add_space(4.0);
        if follows {
            if let Some(hour) = hour_slider(ui, &t.sunrise, &mut self.hours.sunrise, 3.0, 11.0) {
                self.save(&[("sunrise", quoted(&hour))]);
            }
            if let Some(hour) = hour_slider(ui, &t.sunset, &mut self.hours.sunset, 13.0, 23.0) {
                self.save(&[("sunset", quoted(&hour))]);
            }
        } else if let Some(hour) = hour_slider(ui, &t.fixed, &mut self.hours.fixed, 0.0, 23.75) {
            self.save(&[("hour", quoted(&hour))]);
        }
    }

    fn rest(&mut self, ui: &mut Ui, t: &Words) {
        title(ui, &t.battery);
        let rules = [
            (OnBattery::Still, "still", &t.battery_still, Some(t.battery_still_note.as_str())),
            (OnBattery::Slow, "slow", &t.battery_slow, None),
            (OnBattery::Run, "run", &t.battery_run, None),
        ];
        for (rule, word, text, more) in rules {
            if choice(ui, true, self.config.on_battery == rule, text, more).clicked() {
                self.save(&[("on_battery", quoted(word))]);
            }
        }
        ui.add_space(20.0);
        title(ui, &t.rest);
        let covered = self.config.pause_when_covered;
        if choice(ui, false, covered, &t.covered, Some(&t.covered_note)).changed() {
            self.save(&[("pause_when_covered", (!covered).to_string())]);
        }
    }

    fn computer(&mut self, ui: &mut Ui, t: &Words, context: &Context) {
        title(ui, &t.system);
        if choice(ui, false, self.autostart, &t.autostart, None).changed() {
            self.problem = self.desk.set_autostart(!self.autostart).err();
            self.autostart = self.desk.autostart();
        }
        if self.running {
            ui.add_space(4.0);
            if ui.horizontal(|ui| plain_button(ui, &t.stop).clicked()).inner {
                self.work(context, |desk| Answer::Done(desk.stop()));
            }
        }
        ui.add_space(20.0);
        title(ui, &t.language);
        ui.horizontal(|ui| {
            for (language, word, name) in [(Language::En, "en", "English"), (Language::Pl, "pl", "Polski")] {
                if chip(ui, self.config.language == language, name).clicked() {
                    self.save(&[("language", quoted(word))]);
                }
            }
        });
        ui.add_space(20.0);
        note(ui, &t.file);
        note(ui, &config::file().display().to_string());
    }
}

/* Answers with the hour as text once the hand lets go or a key has moved it. */
fn hour_slider(ui: &mut Ui, text: &str, hour: &mut f64, from: f64, to: f64) -> Option<String> {
    ui.label(text);
    ui.spacing_mut().slider_width = (ui.available_width() - 80.0).clamp(120.0, 300.0);
    let slider =
        Slider::new(hour, from..=to).step_by(0.25).custom_formatter(|hour, _| clock(hour)).custom_parser(|text| {
            let (hours, minutes) = text.split_once(':').unwrap_or((text, "0"));
            Some(hours.trim().parse::<f64>().ok()? + minutes.trim().parse::<f64>().ok()? / 60.0)
        });
    let response = ui
        .scope(|ui| {
            let rail = colours(ui.visuals()).line;
            ui.visuals_mut().widgets.inactive.bg_fill = rail;
            ui.name_inputs(text, |ui| ui.add(slider))
        })
        .inner;
    (response.drag_stopped() || (response.changed() && !response.dragged())).then(|| clock(*hour))
}

impl eframe::App for Gallery {
    fn ui(&mut self, ui: &mut Ui, _frame: &mut eframe::Frame) {
        self.draw(ui);
    }
}
