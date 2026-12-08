static int topbar = 1;

static const char *fonts[] = {
	"GoogleSansCode Nerd Font:pixelsize=18"
};
static const char *prompt      = NULL;
static const char *colors[SchemeLast][2] = {
	[SchemeNorm] = { "#ebdbb2", "#282828" },
	[SchemeSel] = { "#282828", "#d79921" },
	[SchemeOut] = { "#282828", "#8ec07c" },
};

static unsigned int lines      = 12;

static const char worddelimiters[] = " ";
