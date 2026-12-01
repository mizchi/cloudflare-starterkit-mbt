// Minimal Cloudflare Worker fetch handler in MoonBit.
//
// The generated JS calls `globalThis.__appServerFetch(request, env, ctx)`
// from src/worker.ts (wrangler bundles src/worker.ts + this MoonBit
// output into a single dist/worker.js at deploy time). This file
// registers that global at module-init time. Add more routes via
// `@mars.Server::<method>(...)` in `build_app()`.

///|
fn handle_health(ctx : @mars.Context) -> Unit {
  ctx.json(
    Json::object({
      "ok": Json::boolean(true),
      "service": Json::string("cf-mbt-app"),
    }),
  )
}

///|
fn handle_root(ctx : @mars.Context) -> Unit {
  ctx.text("cf-mbt-app is alive\n")
}

///|
fn build_app() -> @mars.Server {
  let app = @mars.Server::new()
  app.get("/", @mars.handler(fn(ctx) { handle_root(ctx) }))
  app.get("/health", @mars.handler(fn(ctx) { handle_health(ctx) }))
  app
}

///|
extern "js" fn register_cloudflare_fetch(handler : @mars.AppHandler) -> Unit =
  #| (handler) => {
  #|   globalThis.__appServerFetch = async (request, env, ctx) => {
  #|     globalThis.__appServerEnv = env ?? {};
  #|     globalThis.__appServerCtx = ctx;
  #|     return handler(request);
  #|   };
  #| }

///|
fn main {
  register_cloudflare_fetch(build_app().to_handler())
}
