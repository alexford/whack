# CLAUDE.md

Whack is "Rack for games": an experimental Ruby game framework where a game is any object that responds to `call(env)`, and games can be wrapped in middleware the way Rack apps are. It is very early and incomplete, so expect to change APIs freely. Rendering goes through Gosu.

## Commands

```sh
bundle install
bundle exec rake            # default task = rspec
bundle exec rspec spec/whack/layer_spec.rb   # single file
bundle exec rubocop         # lint (should stay at zero offenses)
./bin/whackup               # run ./config.wu in a Gosu window (needs a display)
./bin/console               # Pry session with whack loaded
```

Ruby >= 3.2 (`.ruby-version` is 3.3.0). Runtime deps: `gosu`, `zeitwerk`.

## The game contract

```ruby
state, layers = game.call(env)
```

- `env` is built by `Runners::Base#env`: `{ environment:, window: { width:, height: }, clock:, input: { keys: [...] } }`. `clock` is seconds since `run` started (monotonic). `keys` holds the Gosu button ids currently held down.
- The return value is `[state_hash, layers]`. `layers` is an Array of layers, and each layer is a plain Array or a `Whack::Layer` of drawable objects (anything with `#draw`).
- The runner currently stores `state` but never passes it back into `env`. Games are expected to be stateless per call.

## Architecture (lib/whack)

- `whack.rb`: Zeitwerk `for_gem` loader. It aliases `Whack::Backend = Gosu`, so `Backend::Color`, `Backend.translate`, `Backend.fps` and so on are Gosu APIs.
- `builder.rb`: adapted almost line-for-line from `Rack::Builder`. `.wu` files ("whackup", like `config.ru`) are evaluated with `use Middleware, *args` and `run app_or_block`. `to_app` wraps the middleware so the first `use` is outermost.
- `server.rb`: holds the hardcoded base env (1920x1080, `'development'`) and creates a runner (default `Runners::Gosu`).
- `runners/base.rb`: the runner-agnostic loop state (clock, frame, layers) plus `call_game!`. `runners/gosu.rb` subclasses `Gosu::Window`: `update` calls the game once per tick (60 Hz) and `draw` renders the layers. It also tracks held keys from `button_down`/`button_up`.
- `layer.rb`: `Whack::Layer < Array`. It has an `order` (z-sorting, constants in `constants.rb`) and an `offset` applied via `backend.translate`. A failing object `#draw` is rescued and printed. `Layer.from_layers` prepares a game's layers for drawing: it drops empty ones, wraps plain Arrays with their index as an implicit order, keeps the explicit `order` of existing Layers, and sorts.
- `objects/`: drawables. `Base` (x, y, w, h, color, `position`/`dimensions` helpers, and `draw` as a rect) does `include Whack::Backend`, so it calls Gosu module methods like `draw_rect` and `Font` directly. `Rectangle` is just `Base`. `Text` takes a font size and draws with `Gosu::Font`. `RectangleVectors` is an experimental motion-trail rect.
- `stats.rb`: example middleware. It times the inner app and appends a `LAYER_ORDER_SYSTEM_OVERLAY` layer with FPS, object count and game time.
- `utils.rb` / `runner_helpers.rb`: monotonic timing helpers and moving averages over the last 100 samples.

## Conventions and gotchas

- Every file starts with `# frozen_string_literal: true`. RuboCop runs with `NewCops: enable` (rubocop-rake, rubocop-rspec). Short params like `x, y, w, h` are allowed.
- Zeitwerk maps file names to constants (`rectangle_vectors.rb` maps to `RectangleVectors`). New files must define the matching constant. `constants.rb` defines no `Whack::Constants`, so `whack.rb` loads it with an explicit `require_relative`.
- Ruby 3.3 forwarding rules apply. Use anonymous `**`/`&` forwarding, except where blocks are captured in procs (see `Builder#use`).
- Specs live in `spec/`, mirror `lib/`, use `describe` without the `RSpec.` prefix, and run with `verify_partial_doubles`. To keep specs free of a window, inject a `class_double(Whack::Backend)` (for example `Layer#draw(backend:)`) instead of calling Gosu.
- `config.wu` is a minimal demo, and `examples/` is currently empty. The fuller example game lives at https://github.com/alexford/whack-example.
