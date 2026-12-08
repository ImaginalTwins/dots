static const unsigned int borderpx  = 1;
static const unsigned int snap      = 32;
static const unsigned int systraypinning = 0;
static const unsigned int systrayspacing = 2;
static const int systraypinningfailfirst = 1;
static const int showsystray        = 1;
static const int showbar            = 1;
static const int topbar             = 1;
static const char *fonts[]          = { "GoogleSansCode Nerd Font:pixelsize=14" };
static const char *colors[][3]      = {
	[SchemeNorm] = { "#a89984", "#282828", "#504945" },
	[SchemeSel]  = { "#282828", "#d79921", "#fe8019" },
};

static const char *tags[] = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "S" };

static const Rule rules[] = {
	{ "Gimp",       NULL,     NULL,  0,         1,          -1 },
};

static const float mfact        = 0.50;
static const int nmaster        = 1;
static const int resizehints    = 0;
static const int lockfullscreen = 1;
static const int refreshrate    = 120;

static void
dwindle(Monitor *m)
{
	Client *c;
	unsigned int i, n;
	int x, y, w, h, s;

	for (n = 0, c = nexttiled(m->clients); c; c = nexttiled(c->next), n++);
	if (!n)
		return;

	x = m->wx;
	y = m->wy;
	w = m->ww;
	h = m->wh;

	for (i = 0, c = nexttiled(m->clients); c; c = nexttiled(c->next), i++) {
		if (i == n - 1 || (i % 2 ? h : w) < 120) {
			resize(c, x, y, w - 2 * c->bw, h - 2 * c->bw, 0);
		} else if (i % 2 == 0) {
			s = w * (i ? 0.5 : m->mfact);
			resize(c, x, y, s - 2 * c->bw, h - 2 * c->bw, 0);
			x += s;
			w -= s;
		} else {
			s = h / 2;
			resize(c, x, y, w - 2 * c->bw, s - 2 * c->bw, 0);
			y += s;
			h -= s;
		}
	}
}

static const Layout layouts[] = {
	{ "[\\]", dwindle },
};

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

#define MODKEY Mod4Mask
#define TAGKEYS(KEY,TAG) \
	{ MODKEY,             KEY, view, {.ui = 1 << TAG} }, \
	{ MODKEY|ShiftMask,   KEY, tag,  {.ui = 1 << TAG} },

#define SHCMD(cmd) { .v = (const char*[]){ "/bin/sh", "-c", cmd, NULL } }
#define SHOT "\"$HOME/Images/%Y-%m-%d_%H-%M-%S.png\""

static char dmenumon[2] = "0";
static const char *dmenucmd[] = { "dmenu_drun", "-m", dmenumon, "-i", "-p", "Search Apps....", NULL };
static const char *termcmd[]  = { "st", NULL };

static const Key keys[] = {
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

	{ MODKEY,               XK_Print,  spawn,          SHCMD("scrot " SHOT) },
	{ MODKEY|ShiftMask,     XK_Print,  spawn,          SHCMD("sleep 0.2; scrot -s " SHOT) },
	{ MODKEY|ControlMask,   XK_Print,  spawn,          SHCMD("sleep 0.2; f=$(mktemp -u --suffix=.png); scrot -s \"$f\" && xclip -selection clipboard -t image/png -i \"$f\"; rm -f \"$f\"") },

	{ MODKEY,               XK_n,      spawn,          SHCMD("dunstctl set-paused toggle") },
	{ MODKEY|ShiftMask,     XK_n,      spawn,          SHCMD("dunstctl close-all") },
};

static const Button buttons[] = {
	{ ClkClientWin,  MODKEY,  Button1, movemouse,      {0} },
	{ ClkClientWin,  MODKEY,  Button2, togglefloating, {0} },
	{ ClkClientWin,  MODKEY,  Button3, resizemouse,    {0} },
	{ ClkTagBar,     0,       Button1, view,           {0} },
	{ ClkTagBar,     0,       Button3, toggleview,     {0} },
	{ ClkTagBar,     MODKEY,  Button1, tag,            {0} },
	{ ClkTagBar,     MODKEY,  Button3, toggletag,      {0} },
};
