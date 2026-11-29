static void
fibonacci(Monitor *m, int spiral)
{
	unsigned int i = 0, n = 0;
	int first;
	struct wlr_box area, geo, rest;
	Client *c;

	wl_list_for_each(c, &clients, link)
		if (VISIBLEON(c, m) && !c->isfloating && !c->isfullscreen)
			n++;
	if (n == 0)
		return;

	area = m->w;
	wl_list_for_each(c, &clients, link) {
		if (!VISIBLEON(c, m) || c->isfloating || c->isfullscreen)
			continue;

		geo = area;
		if (i < n - 1) {
			rest = area;
			first = !spiral || (i % 4) < 2;
			if (i % 2 == 0) {
				geo.width = area.width / 2;
				rest.width = area.width - geo.width;
				if (first) {
					rest.x = area.x + geo.width;
				} else {
					geo.x = area.x + rest.width;
				}
			} else {
				geo.height = area.height / 2;
				rest.height = area.height - geo.height;
				if (first) {
					rest.y = area.y + geo.height;
				} else {
					geo.y = area.y + rest.height;
				}
			}
			area = rest;
		}
		resize(c, geo, 0);
		i++;
	}
}

static void
dwindle(Monitor *m)
{
	fibonacci(m, 0);
}

static void
spiral(Monitor *m)
{
	fibonacci(m, 1);
}
