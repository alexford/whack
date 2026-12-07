# CLAUDE.md

Whack is "Rack for games": an experimental Ruby game framework where a game is any object that responds to `call(env)`, and games can be wrapped in middleware the way Rack apps are. It is very early and incomplete, so expect to change APIs freely. Rendering currently uses Gosu, behind a small backend contract (`Whack::Backend`) so the backend could be swapped later.

## Commands

```sh
bundle install
bundle exec rake            # default task = rspec
bundle exec rspec spec/whack/layer_spec.rb   # single file
bundle exec rspec --tag '~visual'            # skip specs that need OpenGL
WHACK_HEADED=1 bundle exec rspec --tag visual  # watch visual specs render live
bundle exec rubocop         # lint (should stay at zero offenses)
./bin/whackup               # run ./config.wu in a Gosu window (needs a display)
./bin/console               # Pry session with whack loaded
```

Ruby >= 3.2 (`.ruby-version` is 3.3.0). Runtime deps: `gosu`, `zeitwerk`.

## The game contract

```ruby
state, layers = game.call(env)
```

- `env` is built by `Runners::Base#env`: `{ environment:, window: { width:, height: }, clock:, input: { keys: [...] } }`. `clock` is seconds since `run` started (monotonic). `Runners::Headless` lets you set it explicitly instead. `keys` holds Symbols for the buttons currently held down (`:left`, `:a`, `:space`, `:mouse_left`, `:gp_button_0`; Gosu's `KB_`/`MS_`/`GP_` constant names, lowercased, with `KB_` dropped and `MS_` becoming `mouse_`).
- The return value is `[state_hash, layers]`. `layers` is an Array of layers, and each layer is a plain Array or a `Whack::Layer` of drawable objects (anything with `#draw(backend)`).
- The runner currently stores `state` but never passes it back into `env`. Games are expected to be stateless per call.

## Architecture (lib/whack)

- `whack.rb`: Zeitwerk `for_gem` loader. Its one line `Whack::Backend = Whack::Backends::Gosu` chooses the backend.
- `backends/gosu.rb`: the backend contract, implemented on Gosu. It is the only code (with `backends/gosu/`) allowed to reference the Gosu gem, which `spec/whack/gosu_isolation_spec.rb` enforces. The contract:
  - `translate(x, y) { }` and `flush`
  - `fps`
  - `capture(w, h) { } → Whack::Frame`, offscreen via `Gosu.render`
  - `draw_rect(x, y, w, h, color)`
  - `draw_text(text, x, y, size:, color:)`, with fonts cached per size
  - `Runner`, the window runner class

  It also has adapter-specific helpers: `key_name(id)` (Gosu button id → Symbol) and `gosu_color(Whack::Color)`.
- `backends/gosu/runner.rb`: `Backends::Gosu::Runner < Runners::Base` wraps a `Gosu::Window`. `update` calls the game once per tick (60 Hz), `draw` calls `Renderer.draw`, and `button_down`/`button_up` track held keys as Symbols.
- `color.rb`: `Whack::Color`, a `Data` RGBA value (`Color.rgba(r, g, b, a = 255)`, `Color.hex(0xRRGGBB, alpha:)`, `to_a`, and constants `WHITE`/`BLACK`/`GRAY`/`RED`/`GREEN`/`BLUE`/`YELLOW`/`NONE`). Backends convert it to their own color type.
- `frame.rb`: `Whack::Frame` is a backend-agnostic capture made of RGBA bytes. It provides `pixel(x, y) → [r, g, b, a]` and `save(path)`, which uses a backend-supplied saver.
- `renderer.rb`: `Renderer.draw(layers, backend:)` runs `Layer.from_layers`, then draws and flushes each layer. Real windows and headless captures both use it.
- `builder.rb`: adapted almost line-for-line from `Rack::Builder`. `.wu` files ("whackup", like `config.ru`) are evaluated with `use Middleware, *args` and `run app_or_block`. `to_app` wraps the middleware so the first `use` is outermost.
- `server.rb`: holds the hardcoded base env (1920x1080, `'development'`) and creates a runner (default `Whack::Backend::Runner`).
- `runners/base.rb`: the runner-agnostic loop state (clock, frame, layers) plus `call_game!(clock:)`. `runners/headless.rb` runs the game with no window: `step(clock:, keys:)` and `render_frame(...) → Frame`. Pass keys as Symbols.
- `layer.rb`: `Whack::Layer < Array`. It has an `order` (z-sorting, constants in `constants.rb`) and an `offset` applied via `backend.translate`. Each object gets `draw(backend)`, in order, so later objects in a layer draw on top of earlier ones (there's no z within a layer). A failing object `#draw` is rescued and printed, except `Whack::ContractError` (raised for a zero-argument `draw` or a color that isn't a `Whack::Color`), which propagates so API misuse fails loudly. `Layer.from_layers` prepares a game's layers for drawing: it drops empty ones, wraps plain Arrays with their index as an implicit order, keeps the explicit `order` of existing Layers, and sorts.
- `objects/`: drawables implement `draw(backend)` and draw only through the contract. `Base` has x, y, w, h, a `Whack::Color` (default white), `position`/`dimensions` helpers, and `draw` as a rect. `Rectangle` is just `Base`. `Text` draws with `backend.draw_text` at its size and color. `RectangleVectors` is an experimental motion-trail rect.
- `stats.rb`: example middleware. It times the inner app and appends a `LAYER_ORDER_SYSTEM_OVERLAY` layer with FPS (`Backend.fps`), object count and game time.
- `utils.rb` / `runner_helpers.rb`: monotonic timing helpers and moving averages over the last 100 samples.

## Conventions and gotchas

- Every file starts with `# frozen_string_literal: true`. RuboCop runs with `NewCops: enable` (rubocop-rake, rubocop-rspec). Short params like `x, y, w, h` are allowed.
- Zeitwerk maps file names to constants (`rectangle_vectors.rb` maps to `RectangleVectors`). New files must define the matching constant. `constants.rb` defines no `Whack::Constants`, so `whack.rb` loads it with an explicit `require_relative`.
- Ruby 3.3 forwarding rules apply. Use anonymous `**`/`&` forwarding, except where blocks are captured in procs (see `Builder#use`).
- Inside `Whack::Backends`, a bare `Gosu` resolves to Whack's own `Backends::Gosu`. Write `::Gosu` to mean the gem.
- Engine, object and game code uses `Whack::Color`, Symbol key names and the backend contract (the `backend` passed to `draw`, or `Whack::Backend`), never Gosu. Only `lib/whack/backends/gosu*` (plus the `Backend =` line in `whack.rb`) may mention Gosu. Accept a `backend:` keyword argument where practical so specs can inject a double.
- Adding a backend: write a module implementing the contract plus a `Runner`, and point `Whack::Backend` at it in `whack.rb`.
- `Runners::Headless.new(game, env, backend:)` takes a keyword argument, so pass `env` as an explicit hash (`{ window: { width: 100, height: 100 } }`). A bare `window: ...` would be read as a keyword and raise.
- Specs live in `spec/`, mirror `lib/`, use `describe` without the `RSpec.` prefix, and run with `verify_partial_doubles`. Unit specs avoid GL by injecting a `class_double(Whack::Backend)` or `RecordingBackend` (`spec/support/recording_backend.rb`), which records `draw_rect`/`draw_text` calls with the layer offset applied.
- `config.wu` is a minimal demo, and `examples/` is currently empty. The fuller example game lives at https://github.com/alexford/whack-example.

## Visual acceptance specs

- Specs in `spec/acceptance/` are automatically tagged `:visual`. They render real frames offscreen through the backend and assert on pixels, using helpers from `spec/support/visual_helpers.rb`:
  - `render_layers(layers, width:, height:)` renders a list of layers.
  - `render_game(app, clock:, keys:)` runs a whole game, middleware included, through `Runners::Headless`.
  - `expect(frame).to have_color_at(x, y, color)` checks one pixel. `color` is `[r, g, b, a]` or a `Whack::Color`.
- When a pixel assertion fails, the frame is saved to `tmp/visual_failures/<example>.png` (gitignored) and the path is printed.
- Probe the centers of solid shapes. Don't probe edges (anti-aliasing) or text (fonts differ by platform).
- Headed mode: `WHACK_HEADED=1` also shows each example live in `spec/support/gosu_preview_window.rb` (Gosu backend only; other backends skip it with a warning). `WHACK_HEADED_SECONDS` sets how long each stays open (default 0.5). Space, Esc or Enter skips to the next example, and P pauses. Assertions always use the offscreen render, so they don't depend on the mode.
- These specs need an OpenGL context. Headless Linux CI needs `xvfb-run -a bundle exec rspec`, or run with `--tag '~visual'`.
