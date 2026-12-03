/* dwm 6.8 - migrado desde river + wideriver (Rose Pine). Sin parches. */

/* apariencia */
static const unsigned int borderpx  = 1;
static const unsigned int gappx     = 5;        /* gaps internos y externos (usado por dwindle) */
static const unsigned int snap      = 32;
/* systray (requiere el parche dwm-systray-6.8.diff) */
static const unsigned int systraypinning = 0;
static const unsigned int systrayspacing = 2;
static const int systraypinningfailfirst = 1;
static const int showsystray        = 1;
static const int showbar            = 1;
static const int topbar             = 1;
static const char *fonts[]          = { "GoogleSansCode Nerd Font:pixelsize=14" };
static const char *colors[][3]      = {
	/*               fg         bg         border   */
	[SchemeNorm] = { "#908caa", "#191724", "#403d52" },
	[SchemeSel]  = { "#191724", "#c4a7e7", "#eb6f92" },
};

/* tags: 1-9, 10 (Super+0) y S (el tag 1024 de river) */
static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "S" };

static const Rule rules[] = {
	/* class        instance  title  tags mask  isfloating  monitor */
	{ "Gimp",       NULL,     NULL,  0,         1,          -1 },
};

/* layout */
static const float mfact        = 0.50;
static const int nmaster        = 1;
static const int resizehints    = 0;
static const int lockfullscreen = 1;
static const int refreshrate    = 120;

/* dwindle: 1 master a la izquierda; el resto divide el espacio restante
 * alternando arriba/abajo e izquierda/derecha. */
static void
dwindle(Monitor *m)
{
	Client *c;
	unsigned int i, n;
	int x, y, w, h, s, g = gappx;

	for (n = 0, c = nexttiled(m->clients); c; c = nexttiled(c->next), n++);
	if (!n)
		return;

	x = m->wx + g;
	y = m->wy + g;
	w = m->ww - 2 * g;
	h = m->wh - 2 * g;

	for (i = 0, c = nexttiled(m->clients); c; c = nexttiled(c->next), i++) {
		/* el ultimo (o uno sin lugar para dividir) toma todo lo que queda */
		if (i == n - 1 || (i % 2 ? h : w) < 120) {
			resize(c, x, y, w - 2 * c->bw, h - 2 * c->bw, 0);
		} else if (i % 2 == 0) {
			s = (w - g) * (i ? 0.5 : m->mfact);
			resize(c, x, y, s - 2 * c->bw, h - 2 * c->bw, 0);
			x += s + g;
			w -= s + g;
		} else {
			s = (h - g) / 2;
			resize(c, x, y, w - 2 * c->bw, s - 2 * c->bw, 0);
			y += s + g;
			h -= s + g;
		}
	}
}

static const Layout layouts[] = {
	{ "[\\]", dwindle },
};

/* equivalente a "focus-follows-cursor disabled", sin parchear dwm.c:
 * se desactivan los eventos de movimiento del mouse; el foco cambia con click. */
__attribute__((constructor)) static void
nofocusfollowsmouse(void)
{
	handler[EnterNotify] = NULL;
	handler[MotionNotify] = NULL;
}

static void
togglefullscr(const Arg *arg)
{
	if (selmon->sel)
		setfullscreen(selmon->sel, !selmon->sel->isfullscreen);
}

/* teclas */
#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,             KEY, view, {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,   KEY, tag,  {.ui = 1 << TAG} },

#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }
#define SHOT "\"$HOME/Images/%Y-%m-%d_%H-%M-%S.png\""

/* comandos */
static char dmenumon[2] = "0";
static const char *dmenucmd[] = { "dmenu_drun", "-m", dmenumon, "-i", "-p", "Search Apps....", NULL };
static const char *termcmd[]  = { "alacritty", NULL };

static const Key keys[] = {
	/* modificador          tecla      funcion         argumento */
	{ MODKEY,               XK_Return, spawn,          {.v = termcmd } },
	{ MODKEY,               XK_d,      spawn,          {.v = dmenucmd } },
	{ MODKEY,               XK_w,      killclient,     {0} },
	{ MODKEY|ShiftMask,     XK_q,      quit,           {0} },
	{ MODKEY,               XK_s,      togglefloating, {0} },
	{ MODKEY,               XK_f,      togglefullscr,  {0} },
	{ MODKEY,               XK_Left,   focusstack,     {.i = -1 } },
	{ MODKEY,               XK_Up,     focusstack,     {.i = -1 } },
	{ MODKEY,               XK_Right,  focusstack,     {.i = +1 } },
	{ MODKEY,               XK_Down,   focusstack,     {.i = +1 } },
	TAGKEYS(                XK_1,      0)
	TAGKEYS(                XK_2,      1)
	TAGKEYS(                XK_3,      2)
	TAGKEYS(                XK_4,      3)
	TAGKEYS(                XK_5,      4)
	TAGKEYS(                XK_6,      5)
	TAGKEYS(                XK_7,      6)
	TAGKEYS(                XK_8,      7)
	TAGKEYS(                XK_9,      8)
	TAGKEYS(                XK_0,      9)
	{ MODKEY,               XK_i,      toggleview,     {.ui = 1 << 10 } },
	{ MODKEY|ShiftMask,     XK_s,      tag,            {.ui = 1 << 10 } },

	/* capturas */
	{ MODKEY,               XK_Print,  spawn,          SHCMD("scrot " SHOT) },
	{ MODKEY|ShiftMask,     XK_Print,  spawn,          SHCMD("sleep 0.2; scrot -s " SHOT) },
	{ MODKEY|ControlMask,   XK_Print,  spawn,          SHCMD("sleep 0.2; f=$(mktemp -u --suffix=.png); scrot -s \"$f\" && xclip -selection clipboard -t image/png -i \"$f\"; rm -f \"$f\"") },

	/* notificaciones (reemplaza los clicks del modulo de waybar) */
	{ MODKEY,               XK_n,      spawn,          SHCMD("dunstctl set-paused toggle") },
	{ MODKEY|ShiftMask,     XK_n,      spawn,          SHCMD("dunstctl close-all") },
};

/* mouse */
static const Button buttons[] = {
	/* click         mascara  boton    funcion         argumento */
	{ ClkClientWin,  MODKEY,  Button1, movemouse,      {0} },
	{ ClkClientWin,  MODKEY,  Button2, togglefloating, {0} },
	{ ClkClientWin,  MODKEY,  Button3, resizemouse,    {0} },
	{ ClkTagBar,     0,       Button1, view,           {0} },
	{ ClkTagBar,     0,       Button3, toggleview,     {0} },
	{ ClkTagBar,     MODKEY,  Button1, tag,            {0} },
	{ ClkTagBar,     MODKEY,  Button3, toggletag,      {0} },
};
