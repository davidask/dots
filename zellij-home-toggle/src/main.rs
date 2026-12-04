// Toggles between the `home` session and the session it was entered from.
//
// Every session runs its own instance of this plugin, so the session left for `home` is kept in a
// file on the host, where the instance in `home` reads it back.
use std::collections::BTreeMap;
use zellij_tile::prelude::*;

const HOME_SESSION: &str = "home";
const STATE_DIR: &str = "$HOME/.local/state/zellij";
const PREVIOUS_FILE: &str = "$HOME/.local/state/zellij/previous-session";

#[derive(Default)]
struct State {
    current_session: Option<String>,
    is_toggle_pending: bool,
}

register_plugin!(State);

impl State {
    fn toggle(&mut self) {
        let Some(current) = self.current_session.clone() else {
            // The first session update has not arrived yet; toggle once it does.
            self.is_toggle_pending = true;
            return;
        };
        self.is_toggle_pending = false;
        if current == HOME_SESSION {
            run_command(
                &["sh", "-c", &format!("cat \"{PREVIOUS_FILE}\"")],
                BTreeMap::new(),
            );
            return;
        }
        // The name goes in as an argument, so the shell never reads it as code.
        run_command(
            &[
                "sh",
                "-c",
                &format!("mkdir -p \"{STATE_DIR}\" && printf %s \"$1\" > \"{PREVIOUS_FILE}\""),
                "sh",
                &current,
            ],
            BTreeMap::new(),
        );
        switch_session(Some(HOME_SESSION));
    }
}

impl ZellijPlugin for State {
    fn load(&mut self, _configuration: BTreeMap<String, String>) {
        request_permission(&[
            PermissionType::ReadApplicationState,
            PermissionType::ChangeApplicationState,
            PermissionType::RunCommands,
        ]);
        subscribe(&[EventType::SessionUpdate, EventType::RunCommandResult]);
    }

    fn update(&mut self, event: Event) -> bool {
        match event {
            Event::SessionUpdate(sessions, _resurrectable) => {
                self.current_session = sessions
                    .into_iter()
                    .find(|session| session.is_current_session)
                    .map(|session| session.name);
                if self.is_toggle_pending {
                    self.toggle();
                }
            }
            Event::RunCommandResult(Some(0), stdout, _stderr, _context) => {
                let previous = String::from_utf8_lossy(&stdout).trim().to_string();
                if !previous.is_empty() && previous != HOME_SESSION {
                    switch_session(Some(&previous));
                }
            }
            _ => {}
        }
        false
    }

    fn pipe(&mut self, _pipe_message: PipeMessage) -> bool {
        self.toggle();
        false
    }
}
