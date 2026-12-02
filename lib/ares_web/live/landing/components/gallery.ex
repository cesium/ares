defmodule AresWeb.Components.Gallery do
  @moduledoc """
  A full-width strip of photos that loops sideways on its own and pauses on
  hover (see `.marquee` in app.css). Render it outside padded sections so it
  runs edge to edge.

  The strip is drawn twice, in sync: photos in ASCII (like the hero), and
  over them the real photos, visible only through a lens in the middle of
  the screen. Each photo develops as it passes the centre,
  on touch screens too.
  """
  use Phoenix.Component

  alias AresWeb.Components.Ascii

  @art_dir Path.join(__DIR__, "gallery")
  @art (for file <- File.ls!(@art_dir), Path.extname(file) == ".txt", into: %{} do
          path = Path.join(@art_dir, file)
          @external_resource path
          {Path.rootname(file), Ascii.read!(path)}
        end)

  attr :id, :string, default: "landing-gallery"
  attr :images, :list, required: true
  attr :class, :any, default: nil

  def gallery(assigns) do
    assigns = assign(assigns, :art, @art)

    ~H"""
    <div class={@class}>
      <div
        id={@id}
        phx-hook=".Gallery"
        phx-update="ignore"
        class="relative overflow-x-auto motion-safe:overflow-hidden motion-safe:mask-x-from-92%"
      >
        <.strip :let={src} images={@images} class="motion-reduce:hidden">
          <% art = @art[Path.basename(src, Path.extname(src))] %>
          <div :if={art} class={[Ascii.scene_class(), "size-full"]} style={Ascii.scene_style(art)}>
            <pre class="text-subtle">{art}</pre>
          </div>
          <img
            :if={!art}
            src={src}
            alt=""
            loading="eager"
            decoding="async"
            class="size-full object-cover"
          />
        </.strip>

        <div class="pointer-events-none absolute inset-0 motion-safe:clip-lens motion-reduce:static">
          <.strip :let={src} images={@images}>
            <img
              src={src}
              alt=""
              loading="eager"
              decoding="async"
              class="size-full object-cover motion-safe:transition-transform motion-safe:duration-450 motion-safe:ease-lens motion-safe:will-change-transform motion-safe:data-zoomed:scale-107 motion-safe:data-zoomed:duration-3000 motion-safe:data-zoomed:ease-lens-slow"
            />
          </.strip>
        </div>
      </div>

      <div class="mt-4 page-px flex justify-end">
        <.link
          navigate="/gallery"
          class="font-jersey10 uppercase text-xl leading-none text-foreground underline decoration-secondary decoration-2 underline-offset-4 transition-colors hover:text-secondary"
        >
          All photos
        </.link>
      </div>
    </div>

    <script :type={Phoenix.LiveView.ColocatedHook} name=".Gallery">
      // Interactive ASCII hover on the wings (matching AsciiBee); hovering the
      // central lens springs smoothly onto the nearest full image and eases in
      // a slow zoom on that photo alone.
      const ALT = "|~"
      const RADIUS = 6
      const HOLD = 500
      const STAGGER = 250

      const grid = (pre) => {
        const lines = pre.textContent.replace(/\n$/, "").split("\n")
        const cols = Math.max(...lines.map((l) => l.length))
        const n = lines.length * cols
        return {
          pre,
          rows: lines.length,
          cols,
          art: lines.map((l) => l.padEnd(cols)),
          alt: Array.from({ length: n }, () => ALT[(Math.random() * ALT.length) | 0]),
          delay: Float32Array.from({ length: n }, () => Math.random() * STAGGER),
          since: new Float64Array(n),
          until: new Float64Array(n),
          last: null,
          frame: null
        }
      }

      const draw = (layer, glyph) => {
        let out = ""
        for (let y = 0; y < layer.rows; y++) {
          for (let x = 0; x < layer.cols; x++) out += glyph(y * layer.cols + x, layer.art[y][x])
          out += "\n"
        }
        if (out !== layer.last) layer.pre.textContent = layer.last = out
      }

      export default {
        mounted() {
          if (matchMedia("(prefers-reduced-motion: reduce)").matches) return

          const tracks = [...this.el.querySelectorAll(".marquee-track")]
          const tiles = [...tracks[0].children].map((li) => li.firstElementChild)
          const lensImages = [...tracks[1].querySelectorAll("img")]
          const layers = [...this.el.querySelectorAll(":scope > .marquee-track pre")].map(grid)

          let mode = "cruise" // "cruise" | "snap" | "resume"
          let rate = 1
          let vel = 1000
          let scrollTime = 0
          let targetTime = 0
          let duration = 40000
          let zoomedImg = null
          let animFrame = null
          let prev = performance.now()

          const anims = () => tracks.flatMap((t) => t.getAnimations())

          const setAnims = (fn) => {
            for (const anim of anims()) fn(anim)
          }

          const wrap = (t) => ((t % duration) + duration) % duration

          const tick = (now) => {
            const dt = Math.min(0.033, (now - prev) / 1000)
            prev = now

            if (mode === "snap") {
              // Critically damped spring (omega = 8) preserves entry momentum
              const accel = -64 * (scrollTime - targetTime) - 16 * vel
              vel += accel * dt
              scrollTime += vel * dt
              const t = wrap(scrollTime)
              setAnims((anim) => {
                anim.playbackRate = 0
                anim.currentTime = t
              })
              if (Math.abs(targetTime - scrollTime) < 2 && Math.abs(vel) < 20) {
                scrollTime = targetTime
                vel = 0
                const exact = wrap(scrollTime)
                setAnims((anim) => {
                  anim.currentTime = exact
                })
                animFrame = null
              } else {
                animFrame = requestAnimationFrame(tick)
              }
            } else if (mode === "resume") {
              rate += (1 - rate) * Math.min(1, dt * 6)
              vel = rate * 1000
              if (1 - rate < 0.01) {
                rate = 1
                vel = 1000
                mode = "cruise"
                setAnims((anim) => {
                  anim.playbackRate = 1
                })
                animFrame = null
              } else {
                setAnims((anim) => {
                  anim.playbackRate = rate
                })
                animFrame = requestAnimationFrame(tick)
              }
            } else {
              animFrame = null
            }
          }

          const lockLens = () => {
            if (mode === "snap") return

            const primary = anims()[0]
            if (!primary) return

            duration = primary.effect?.getComputedTiming().duration || 40000
            scrollTime = primary.currentTime ?? 0
            vel = mode === "cruise" ? 1000 : rate * 1000

            const elRect = this.el.getBoundingClientRect()
            const centerX = elRect.left + elRect.width / 2
            let bestIdx = 0
            let bestDx = Infinity
            tiles.forEach((tile, idx) => {
              const r = tile.getBoundingClientRect()
              const dx = r.left + r.width / 2 - centerX
              if (Math.abs(dx) < Math.abs(bestDx)) {
                bestDx = dx
                bestIdx = idx
              }
            })

            const halfWidth = tracks[0].scrollWidth / 2
            targetTime =
              halfWidth > 0 && Number.isFinite(bestDx)
                ? scrollTime + bestDx * (duration / halfWidth)
                : scrollTime

            if (zoomedImg) delete zoomedImg.dataset.zoomed
            zoomedImg = lensImages[bestIdx] || null
            if (zoomedImg) zoomedImg.dataset.zoomed = "true"

            mode = "snap"
            prev = performance.now()
            cancelAnimationFrame(animFrame)
            animFrame = requestAnimationFrame(tick)
          }

          const unlockLens = () => {
            if (mode !== "snap") return
            if (zoomedImg) {
              delete zoomedImg.dataset.zoomed
              zoomedImg = null
            }
            rate = Math.max(0, Math.min(1, vel / 1000))
            mode = "resume"
            prev = performance.now()
            cancelAnimationFrame(animFrame)
            animFrame = requestAnimationFrame(tick)
          }

          const render = (layer) => {
            const now = performance.now()
            let active = false
            draw(layer, (i, ch) => {
              if (ch === " " || now >= layer.until[i] + layer.delay[i]) return ch
              active = true
              return now >= layer.since[i] + layer.delay[i] ? layer.alt[i] : ch
            })
            layer.frame = active ? requestAnimationFrame(() => render(layer)) : null
          }

          const isInLens = (clientX) => {
            const rect = this.el.getBoundingClientRect()
            const rem = parseFloat(getComputedStyle(document.documentElement).fontSize) || 16
            const lensHalf =
              window.innerWidth >= 640
                ? 15 * rem
                : Math.min(rect.width / 2 - 1.5 * rem, 10.5 * rem)
            return Math.abs(clientX - (rect.left + rect.width / 2)) <= lensHalf
          }

          this.onLeave = () => unlockLens()

          this.onMove = (e) => {
            if (isInLens(e.clientX)) {
              lockLens()
              return
            }

            unlockLens()

            const now = performance.now()
            const ry = Math.ceil(RADIUS / 2)
            for (const layer of layers) {
              const rect = layer.pre.getBoundingClientRect()
              if (
                e.clientX < rect.left - 48 ||
                e.clientX > rect.right + 48 ||
                e.clientY < rect.top - 48 ||
                e.clientY > rect.bottom + 48
              ) {
                continue
              }
              const cx = ((e.clientX - rect.left) / rect.width) * layer.cols
              const cy = ((e.clientY - rect.top) / rect.height) * layer.rows
              for (let y = Math.max(0, Math.floor(cy - ry)); y <= Math.min(layer.rows - 1, cy + ry); y++) {
                for (let x = Math.max(0, Math.floor(cx - RADIUS)); x <= Math.min(layer.cols - 1, cx + RADIUS); x++) {
                  const d = Math.hypot(x - cx, (y - cy) * 2) / RADIUS
                  if (d >= 1) continue
                  const i = y * layer.cols + x
                  if (now >= layer.until[i] + layer.delay[i]) layer.since[i] = now
                  layer.until[i] = Math.max(layer.until[i], now + HOLD * (1 - d))
                }
              }
              if (!layer.frame) render(layer)
            }
          }

          this.el.addEventListener("mouseleave", this.onLeave)
          this.el.addEventListener("mousemove", this.onMove)

          this.cleanup = () => {
            cancelAnimationFrame(animFrame)
            for (const layer of layers) cancelAnimationFrame(layer.frame)
            this.el.removeEventListener("mouseleave", this.onLeave)
            this.el.removeEventListener("mousemove", this.onMove)
          }
        },

        destroyed() {
          this.cleanup?.()
        }
      }
    </script>
    """
  end

  attr :images, :list, required: true
  attr :class, :any, default: nil
  slot :inner_block, required: true

  defp strip(assigns) do
    ~H"""
    <ul class={["marquee-track flex w-max motion-safe:animate-marquee", @class]} aria-hidden="true">
      <li :for={src <- @images ++ @images} class="shrink-0 pr-4">
        <div class="h-56 sm:h-80 aspect-3/2 bg-background overflow-hidden">
          {render_slot(@inner_block, src)}
        </div>
      </li>
    </ul>
    """
  end
end
