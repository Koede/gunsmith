extends SceneTree
## Works out the range's sounds and its paper target and writes them to content/base/range. Run it after changing Sfx.make
## or FiringRange.draw_paper:  godot --headless --path . -s tools/bake_range.gd

func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(Sfx.DIR))
	for n in Sfx.NAMES:
		ResourceSaver.save(Sfx.make(n), Sfx.DIR + n + ".res", ResourceSaver.FLAG_COMPRESS)
	ResourceSaver.save(FiringRange.draw_paper(), FiringRange.PAPER, ResourceSaver.FLAG_COMPRESS)
	print("written to ", Sfx.DIR)
	quit()
