-- siiimple, seconde partie : lue après tous les autres réglages.

local HAUTEUR_TITRE = 40
local MARGE = 8
-- Place gardée en bas pour le dock, qui n'en réserve pas lui-même. Remplacée
-- par installer.sh selon la taille du texte.
local DOCK = tonumber("@DOCK@") or 72

-- Fenêtres ----------------------------------------------------------------

o.workspace_mode({ default = "floating" })

hl.config({
  general = {
    border_size = 1,
    -- Attraper le bord d'une fenêtre pour l'agrandir, sans viser au pixel près.
    resize_on_border = true,
    extend_border_grab_area = 16,
  },
  decoration = {
    rounding = 12,
    shadow = { enabled = true, range = 28, render_power = 3, color = "rgba(00000040)" },
  },
  input = {
    -- C'est le clic qui choisit la fenêtre, pas le simple passage de la souris.
    follow_mouse = 2,
    float_switch_override_focus = 0,
    touchpad = { natural_scroll = true },
  },
  misc = {
    -- Le clic de la molette ne colle rien par surprise.
    middle_click_paste = false,
  },
})

-- Rien ne transparaît derrière une fenêtre.
o.window(".*", { opacity = "1.0 override 1.0 override" })

hl.env("XCURSOR_SIZE", "32")
hl.env("HYPRCURSOR_SIZE", "32")

local function fenetre(adresse)
  for _, f in ipairs(hl.get_windows()) do
    if f.address == adresse then return f end
  end
end

-- La plus grande place possible entre la barre du haut et le dock.
local function grande_place(f)
  local m = f.monitor
  if not m or not m.width then return nil end
  local largeur, hauteur = m.width / m.scale, m.height / m.scale
  if (m.transform or 0) % 2 == 1 then largeur, hauteur = hauteur, largeur end
  local r = m.reserved or {}
  return {
    x = math.floor((m.x or 0) + (r.left or 0) + MARGE),
    y = math.floor((m.y or 0) + (r.top or 0) + MARGE + HAUTEUR_TITRE),
    l = math.floor(largeur - (r.left or 0) - (r.right or 0) - MARGE * 2),
    h = math.floor(hauteur - (r.top or 0) - (r.bottom or 0) - MARGE * 2 - HAUTEUR_TITRE - DOCK),
  }
end

local function poser(f, p)
  hl.dispatch(hl.dsp.window.resize({ x = p.l, y = p.h, relative = false, window = f }))
  hl.dispatch(hl.dsp.window.move({ x = p.x, y = p.y, relative = false, window = f }))
end

local tailles = {}

-- Le bouton vert. Le vrai « maximiser » de Hyprland cache le dock, et avec lui
-- le chemin du retour : la fenêtre prend donc juste toute la place libre. Un
-- second clic lui rend sa taille.
function siiimple.agrandir(adresse)
  local f = fenetre(adresse)
  local p = f and grande_place(f)
  if not p then return end

  local deja = math.abs(f.at.x - p.x) < 4 and math.abs(f.at.y - p.y) < 4
    and math.abs(f.size.x - p.l) < 4 and math.abs(f.size.y - p.h) < 4
  if deja then
    poser(f, tailles[adresse] or {
      x = p.x + math.floor(p.l * 0.14), y = p.y + math.floor(p.h * 0.1),
      l = math.floor(p.l * 0.72), h = math.floor(p.h * 0.8),
    })
  else
    tailles[adresse] = { x = f.at.x, y = f.at.y, l = f.size.x, h = f.size.y }
    poser(f, p)
  end
end

-- Une application s'ouvre en grand. Les petites boîtes de dialogue, qu'Omarchy
-- ne marque pas comme siennes, gardent leur taille.
hl.on("window.open", function(f)
  local adresse, classe = f.address, f.class or ""
  if classe:lower():find("calc") or classe:find("^gcr%-prompter$") then return end
  hl.timer(function()
    local g = fenetre(adresse)
    if g and o.has_tag(g, "omarchy-mode-floated") and (g.fullscreen or 0) == 0 then
      local p = grande_place(g)
      if p then poser(g, p) end
    end
  end, { type = "oneshot", timeout = 60 })
end)

-- Barres de titre -----------------------------------------------------------

if siiimple.ajouter_bouton then
  hl.config({
    plugin = {
      hyprbars = {
        bar_height = HAUTEUR_TITRE,
        bar_buttons_alignment = "left",
        bar_padding = 14,
        bar_button_padding = 12,
        bar_text_font = "Adwaita Sans",
        bar_text_size = 13,
        bar_text_align = "center",
        button_rounding = 12,
        on_double_click = "hyprctl eval 'siiimple.agrandir(\"%WINDOW%\")'",
      },
    },
  })

  -- Le signe reste visible dans chaque bouton : la couleur seule ne dit rien à
  -- qui ne connaît pas macOS, ou distingue mal le rouge du vert.
  for _, b in ipairs({
    { icon = "×", fond = "rgb(ff6159)", action = "hyprctl dispatch 'hl.dsp.window.close({ window = \"address:%WINDOW%\" })'" },
    { icon = "−", fond = "rgb(ffbd2e)", action = "omarchy-hyprland-window-minimize %WINDOW%" },
    { icon = "+", fond = "rgb(28c941)", action = "hyprctl eval 'siiimple.agrandir(\"%WINDOW%\")'" },
  }) do
    siiimple.ajouter_bouton({ bg_color = b.fond, fg_color = "rgb(3a1512)", size = 24, icon = b.icon, action = b.action })
  end

  -- Omarchy laisse le navigateur sans barre de titre, donc sans bouton pour le
  -- fermer. Il en reçoit une comme les autres.
  hl.window_rule({ match = { class = o.chromium_browsers }, ["hyprbars:no_bar"] = false })
end

-- Clavier -------------------------------------------------------------------

-- Volume, luminosité, lecture, et copier-coller avec la touche Windows/Cmd.
require("default.hypr.bindings.media")
require("default.hypr.bindings.clipboard")
hl.unbind("SUPER + CTRL + V")

o.bind("ALT + F4", "Fermer la fenêtre", hl.dsp.window.close())
o.bind("ALT + TAB", "Fenêtre suivante", hl.dsp.window.cycle_next())
o.bind("ALT + TAB", "La mettre devant", hl.dsp.window.bring_to_top())
o.bind("PRINT", "Photo de l'écran", "omarchy-capture-screenshot")
o.bind("XF86PowerOff", "Éteindre", { menu = "system" })

for _, capot in ipairs({ "Lid Switch", "Apple SMC power/lid events", "cros_ec_buttons", "gpio-keys" }) do
  o.bind("switch:on:" .. capot, nil, "omarchy-system-lid-close", { locked = true })
  o.bind("switch:off:" .. capot, nil, "omarchy-system-lid-open", { locked = true })
end

-- Pour la personne qui dépanne : impossibles à taper par accident.
o.bind("SUPER + CTRL + ALT + T", "Dépannage : terminal", o.launch_terminal())
o.bind("SUPER + CTRL + ALT + M", "Dépannage : menu Omarchy", { menu = "root" })

-- Écran d'accueil -----------------------------------------------------------

o.exec_on_start("uwsm-app -- quickshell -n -p " .. os.getenv("HOME") .. "/.config/siiimple/accueil")
