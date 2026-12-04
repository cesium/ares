defmodule AresWeb.Components.AsciiBee do
  @moduledoc """
  Hero scene: the venue's sports hall full of hackers, drawn in dim ASCII
  (`crowd.txt`), with the edition's bee (`bee.txt`) flying through it as the
  only coloured thing. Both are read at compile time; swap `bee.txt` for
  next year's insect.

  On load the scene builds itself: characters pop in at random, from the
  middle of the bee outwards. After that, bee
  characters near the mouse cursor change (see `ALT` in the hook), hold for
  a moment, then settle back.
  """
  use Phoenix.Component

  alias AresWeb.Components.Ascii

  @crowd_path Path.join(__DIR__, "crowd.txt")
  @bee_path Path.join(__DIR__, "bee.txt")
  @external_resource @crowd_path
  @external_resource @bee_path

  @bee_row 12
  @bee_col 42

  crowd = Ascii.read!(@crowd_path)
  bee = @bee_path |> Ascii.read!() |> String.split("\n")

  bee_layer =
    List.duplicate("", @bee_row) ++
      Enum.map(bee, &(String.duplicate(" ", @bee_col) <> &1)) ++
      List.duplicate("", length(String.split(crowd, "\n")) - @bee_row - length(bee))

  @bee Enum.join(bee_layer, "\n")
  @crowd Ascii.cut_out(crowd, @bee)
  @style Ascii.scene_style(@crowd)

  @origin {@bee_row + 20, @bee_col + 57}

  attr :id, :string, default: "ascii-hero"
  attr :class, :any, default: nil

  def ascii_bee(assigns) do
    {row, col} = @origin
    assigns = assign(assigns, crowd: @crowd, bee: @bee, style: @style, row: row, col: col)

    ~H"""
    <div
      id={@id}
      phx-hook=".AsciiBee"
      phx-update="ignore"
      data-build
      data-origin-row={@row}
      data-origin-col={@col}
      class={["group", Ascii.scene_class(), @class]}
      style={@style}
      aria-hidden="true"
    >
      <pre class="text-line motion-safe:group-data-build:invisible">{@crowd}</pre>
      <pre class="text-secondary motion-safe:group-data-build:invisible">{@bee}</pre>
    </div>
    <script :type={Phoenix.LiveView.ColocatedHook} name=".AsciiBee">
      const SPREAD = 1200
      const JITTER = 1000

      const ALT = "|~"
      const RADIUS = 6
      const HOLD = 500
      const STAGGER = 250

      const grid = (pre) => {
        const lines = pre.textContent.replace(/\n$/, "").split("\n")
        const cols = Math.max(...lines.map((l) => l.length))
        return { pre, rows: lines.length, cols, art: lines.map((l) => l.padEnd(cols)), last: null }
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
          const pres = [...this.el.querySelectorAll("pre")]
          if (matchMedia("(prefers-reduced-motion: reduce)").matches) {
            for (const pre of pres) pre.style.visibility = "visible"
            return
          }

          const [crowd, bee] = pres.map(grid)
          const oy = +this.el.dataset.originRow
          const ox = +this.el.dataset.originCol
          const far = Math.hypot(Math.max(ox, crowd.cols - ox) * 0.6, Math.max(oy, crowd.rows - oy))

          for (const layer of [crowd, bee]) {
            layer.start = Float32Array.from({ length: layer.rows * layer.cols }, (_, i) => {
              const y = (i / layer.cols) | 0
              const x = i % layer.cols
              return (Math.hypot((x - ox) * 0.6, y - oy) / far) * SPREAD + Math.random() * JITTER
            })
          }

          const t0 = performance.now()
          const built = (layer, i, ch, now) => {
            return now - t0 < layer.start[i] ? " " : ch
          }

          const build = () => {
            const now = performance.now()
            draw(crowd, (i, ch) => built(crowd, i, ch, now))
            draw(bee, (i, ch) => built(bee, i, ch, now))
            for (const pre of pres) pre.style.visibility = "visible"
            if (now - t0 < SPREAD + JITTER) {
              this.frame = requestAnimationFrame(build)
            } else {
              this.frame = null
              this.hover(bee)
            }
          }
          build()
        },

        hover(bee) {
          const n = bee.rows * bee.cols
          const alt = Array.from({ length: n }, () => ALT[(Math.random() * ALT.length) | 0])
          const delay = Float32Array.from({ length: n }, () => Math.random() * STAGGER)
          const since = new Float64Array(n)
          const until = new Float64Array(n)

          const render = () => {
            const now = performance.now()
            let active = false
            draw(bee, (i, ch) => {
              if (ch === " " || now >= until[i] + delay[i]) return ch
              active = true
              return now >= since[i] + delay[i] ? alt[i] : ch
            })
            this.frame = active ? requestAnimationFrame(render) : null
          }

          this.onMove = (e) => {
            const now = performance.now()
            const rect = bee.pre.getBoundingClientRect()
            const cx = ((e.clientX - rect.left) / rect.width) * bee.cols
            const cy = ((e.clientY - rect.top) / rect.height) * bee.rows
            const ry = Math.ceil(RADIUS / 2)
            for (let y = Math.max(0, Math.floor(cy - ry)); y <= Math.min(bee.rows - 1, cy + ry); y++) {
              for (let x = Math.max(0, Math.floor(cx - RADIUS)); x <= Math.min(bee.cols - 1, cx + RADIUS); x++) {
                const d = Math.hypot(x - cx, (y - cy) * 2) / RADIUS
                if (d >= 1) continue
                const i = y * bee.cols + x
                if (now >= until[i] + delay[i]) since[i] = now
                until[i] = Math.max(until[i], now + HOLD * (1 - d))
              }
            }
            if (!this.frame) render()
          }

          window.addEventListener("mousemove", this.onMove)
        },

        destroyed() {
          cancelAnimationFrame(this.frame)
          if (this.onMove) window.removeEventListener("mousemove", this.onMove)
        }
      }
    </script>
    """
  end
end
