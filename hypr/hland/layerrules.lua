hl.layer_rule({
	name = "vicinae-blur",
	blur = true,
	ignore_alpha = 0,
	match = {
		namespace = "vicinae",
	},
})

hl.layer_rule({
	name = "vicinae-noanim",
	no_anim = true,
	match = {
		namespace = "vicinae",
	},
})

hl.layer_rule({
	name = "quickshell:bar",
	blur = true,
	match = {
		namespace = "quickshell:bar",
	},
})
