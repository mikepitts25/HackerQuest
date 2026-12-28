extends RefCounted
## Use a unique sandbox and let the mixer release its playback streams before
## tearing down the SceneTree. Fast fixed-FPS tests can end within one buffer.

static func drain(tree: SceneTree) -> void:
	var sound := tree.root.get_node_or_null("Audio")
	if sound:
		sound.stop_all()
	for frame in 4:
		OS.delay_msec(30)
		await tree.process_frame


static func output(name: String) -> String:
	var folder := OS.get_environment("HACKERQUEST_QA_OUTPUT")
	return ("/tmp" if folder.is_empty() else folder).path_join(name)


static func work_profile() -> bool:
	var folder := str(ProjectSettings.get_setting("application/config/custom_user_dir_name", ""))
	return folder == "HackerQuest-Work-QA" or folder.begins_with("HackerQuest-Fun-QA-Night-Line-")
