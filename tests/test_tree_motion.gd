extends SceneTree
var failed := false
func ok(cond: bool, msg: String) -> void:
	if not cond:
		failed = true
		printerr("FAIL: ", msg)
func done() -> void:
	quit(1 if failed else 0)

func _init() -> void:
	var M := TreeMotion
	# Claim: one step after another, never overlapping.
	ok(M.fuse(0.0) == 0.0 and M.fuse(M.FUSE_AT) == 0.0, "fuse waits for the pop")
	ok(M.fuse(M.LOCK_AT) == 1.0, "spark reaches the lock as the lock starts")
	ok(M.fuse(M.FUSE_AT + M.FUSE_TIME * 0.25) < M.fuse(M.FUSE_AT + M.FUSE_TIME * 0.75), "spark moves forward")
	ok(M.lock_pose(M.LOCK_AT) == Vector3(0, 0, 1), "lock whole and still until the spark arrives")
	var top := M.lock_pose(M.LOCK_AT + M.LOCK_TIME * M.SHACKLE_SHARE)
	ok(is_equal_approx(top.x, M.SHACKLE_LIFT) and top.y == 0.0 and top.z == 1.0, "shackle up, lock not yet falling")
	var gone := M.lock_pose(M.REVEAL_AT)
	ok(is_equal_approx(gone.y, M.LOCK_DROP) and gone.z == 0.0, "lock dropped and faded")
	ok(not M.opened(M.LOCK_AT) and M.opened(M.LOCK_AT + M.LOCK_TIME * M.SHACKLE_SHARE), "child opens when the shackle is off")
	ok(M.reveal(M.REVEAL_AT) == 0.0 and M.reveal(M.CLAIM_END) == 1.0, "lines draw in after the lock")
	ok(M.CLAIM_END < 3.0, "whole claim under 3 s: %.2f" % M.CLAIM_END)
	# Chapter switch: 3 rings. Out: order 0 = outermost fades first. In: order 0 = innermost comes first.
	ok(is_equal_approx(M.onion_time(3), 2 * M.RING_STEP + M.RING_FADE), "half switch length")
	var mid := M.RING_STEP + M.RING_FADE * 0.1
	ok(M.onion_alpha(0, mid, false) < M.onion_alpha(1, mid, false) and M.onion_alpha(2, mid, false) == 1.0, "out: outer first")
	ok(M.onion_alpha(0, mid, true) > M.onion_alpha(1, mid, true) and M.onion_alpha(2, mid, true) == 0.0, "in: inner first")
	for i in 3:
		ok(M.onion_alpha(i, M.onion_time(3), false) == 0.0, "out: all gone at the end")
		ok(M.onion_alpha(i, M.onion_time(3), true) == 1.0, "in: all back at the end")
	# In, lines lead: ring 0's lines draw, then ring 0 fades in while ring 1's lines draw on from it.
	ok(M.line_in(0, 0.0) == 0.0 and M.line_in(0, M.LINE_IN) == 1.0 and M.line_in(1, M.LINE_IN) == 0.0, "lines ring by ring")
	ok(M.node_in(0, M.LINE_IN) == 0.0 and M.node_in(0, M.LINE_IN + M.RING_FADE) == 1.0, "node fades in after its line")
	for i in 3:
		ok(M.line_in(i, M.appear_time(3)) == 1.0 and M.node_in(i, M.appear_time(3)) == 1.0, "in: all drawn at the end")
	# Ring order comes from TreeLayout.onion: a → b → c.
	var g := {"a": {"parents": []}, "b": {"parents": ["a"]}, "c": {"parents": ["b"]}}
	ok(TreeLayout.onion(g, false)[0] == ["c"] and TreeLayout.onion(g, true)[0] == ["a"], "onion order from the layout")
	done()
