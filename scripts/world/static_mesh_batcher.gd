class_name StaticMeshBatcher
extends RefCounted

## Menggabungkan MeshInstance3D statis berulang ke MultiMeshInstance3D dan merge ArrayMesh per material
## demi menekan draw calls secara drastis di GL Compatibility WebGL tanpa mengubah collider fisik.

const MIN_MULTIMESH_COUNT: int = 4


static func batch_subtree(root: Node3D, min_multimesh_count: int = MIN_MULTIMESH_COUNT) -> Dictionary:
	var batch_container: Node3D = Node3D.new()
	batch_container.name = "BatchedStaticVisuals"
	root.add_child(batch_container)

	var root_inv: Transform3D = root.global_transform.affine_inverse()
	var total_input_meshes: int = 0
	var multimesh_nodes_created: int = 0
	var merged_mesh_nodes_created: int = 0

	# 1. Kelompokkan node occluder (tiang/pagar) agar tiap properti digabung jadi 1 mesh/material tapi tetap bisa transparan per objek
	var occluder_roots: Array[Node3D] = []
	_find_occluder_roots(root, occluder_roots)
	var claimed_meshes: Dictionary = {}

	for occ_root: Node3D in occluder_roots:
		var occ_meshes: Array[MeshInstance3D] = []
		_collect_static_meshes(occ_root, occ_meshes, claimed_meshes, true)
		if occ_meshes.size() <= 1:
			for m: MeshInstance3D in occ_meshes:
				claimed_meshes[m] = true
			continue
		total_input_meshes += occ_meshes.size()
		merged_mesh_nodes_created += _merge_into_parent(occ_root, occ_meshes)
		for m: MeshInstance3D in occ_meshes:
			claimed_meshes[m] = true

	# 2. Kumpulkan seluruh MeshInstance3D statis sisanya (lewati node dynamic_visual & batch_container)
	var remaining_meshes: Array[MeshInstance3D] = []
	_collect_static_meshes(root, remaining_meshes, claimed_meshes, false)
	total_input_meshes += remaining_meshes.size()

	# 3. Grup berdasarkan (Mesh, Material, cast_shadow) -> kandidat MultiMeshInstance3D
	var mm_groups: Dictionary = {}
	for mi: MeshInstance3D in remaining_meshes:
		if mi.mesh == null:
			continue
		var mat: Material = _resolve_material(mi)
		var shadow_mode: int = int(mi.cast_shadow)
		var key: String = "%d_%d_%d" % [mi.mesh.get_instance_id(), mat.get_instance_id() if mat != null else 0, shadow_mode]
		if not mm_groups.has(key):
			mm_groups[key] = []
		(mm_groups[key] as Array).append(mi)

	# 4. Grup yang jumlahnya >= min_multimesh_count diubah ke MultiMeshInstance3D; sisanya digabung per (Material, cast_shadow)
	var merge_buckets: Dictionary = {}
	for key: Variant in mm_groups.keys():
		var group: Array = mm_groups[key] as Array
		if group.size() >= min_multimesh_count:
			var first_mi: MeshInstance3D = group[0] as MeshInstance3D
			var mm: MultiMesh = MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = first_mi.mesh
			mm.instance_count = group.size()
			for i: int in range(group.size()):
				var src: MeshInstance3D = group[i] as MeshInstance3D
				var rel_xform: Transform3D = root_inv * src.global_transform
				mm.set_instance_transform(i, rel_xform)
				src.queue_free()

			var mmi: MultiMeshInstance3D = MultiMeshInstance3D.new()
			mmi.name = "MultiMesh_%d" % multimesh_nodes_created
			mmi.multimesh = mm
			mmi.material_override = _resolve_material(first_mi)
			mmi.cast_shadow = first_mi.cast_shadow
			batch_container.add_child(mmi)
			multimesh_nodes_created += 1
		else:
			for item: Variant in group:
				var mi: MeshInstance3D = item as MeshInstance3D
				var mat: Material = _resolve_material(mi)
				var shadow_mode: int = int(mi.cast_shadow)
				var mkey: String = "%d_%d" % [mat.get_instance_id() if mat != null else 0, shadow_mode]
				if not merge_buckets.has(mkey):
					merge_buckets[mkey] = []
				(merge_buckets[mkey] as Array).append(mi)

	# 5. Merge sisa mesh per (Material, cast_shadow) dengan SurfaceTool menjadi 1 ArrayMesh per bucket
	for mkey: Variant in merge_buckets.keys():
		var bucket: Array = merge_buckets[mkey] as Array
		var merged_mi: MeshInstance3D = _build_merged_mesh_instance(bucket, root_inv, "MergedBatch_%d" % merged_mesh_nodes_created)
		if merged_mi != null:
			batch_container.add_child(merged_mi)
			merged_mesh_nodes_created += 1
			for item: Variant in bucket:
				(item as MeshInstance3D).queue_free()

	return {
		"input_meshes": total_input_meshes,
		"multimesh_nodes": multimesh_nodes_created,
		"merged_mesh_nodes": merged_mesh_nodes_created,
	}


static func _merge_into_parent(parent_node: Node3D, meshes: Array[MeshInstance3D]) -> int:
	var parent_inv: Transform3D = parent_node.global_transform.affine_inverse()
	var buckets: Dictionary = {}
	for mi: MeshInstance3D in meshes:
		if mi.mesh == null:
			continue
		var mat: Material = _resolve_material(mi)
		var mkey: String = "%d_%d" % [mat.get_instance_id() if mat != null else 0, int(mi.cast_shadow)]
		if not buckets.has(mkey):
			buckets[mkey] = []
		(buckets[mkey] as Array).append(mi)

	var created: int = 0
	for mkey: Variant in buckets.keys():
		var bucket: Array = buckets[mkey] as Array
		var merged_mi: MeshInstance3D = _build_merged_mesh_instance(bucket, parent_inv, "MergedOccluder_%d" % created)
		if merged_mi != null:
			parent_node.add_child(merged_mi)
			created += 1
			for item: Variant in bucket:
				(item as MeshInstance3D).queue_free()
	return created


static func _build_merged_mesh_instance(bucket: Array, target_inv: Transform3D, node_name: String) -> MeshInstance3D:
	if bucket.is_empty():
		return null
	var first_mi: MeshInstance3D = bucket[0] as MeshInstance3D
	var st: SurfaceTool = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var appended_any: bool = false
	for item: Variant in bucket:
		var mi: MeshInstance3D = item as MeshInstance3D
		if mi.mesh == null or mi.mesh.get_surface_count() == 0:
			continue
		var rel_xform: Transform3D = target_inv * mi.global_transform
		for surf_idx: int in range(mi.mesh.get_surface_count()):
			st.append_from(mi.mesh, surf_idx, rel_xform)
			appended_any = true

	if not appended_any:
		return null

	var array_mesh: ArrayMesh = st.commit()
	var out_mi: MeshInstance3D = MeshInstance3D.new()
	out_mi.name = node_name
	out_mi.mesh = array_mesh
	out_mi.material_override = _resolve_material(first_mi)
	out_mi.cast_shadow = first_mi.cast_shadow
	return out_mi


static func _find_occluder_roots(node: Node, out_list: Array[Node3D]) -> void:
	if node.get_meta("dynamic_visual", false) == true or node.name == "BatchedStaticVisuals":
		return
	if node is Node3D and node.get_meta("camera_occluder_group", false) == true:
		out_list.append(node as Node3D)
		return
	for child: Node in node.get_children():
		_find_occluder_roots(child, out_list)


static func _collect_static_meshes(node: Node, out_list: Array[MeshInstance3D], claimed: Dictionary, inside_occluder: bool) -> void:
	if node.get_meta("dynamic_visual", false) == true or node.name == "BatchedStaticVisuals":
		return
	if not inside_occluder and node.get_meta("camera_occluder_group", false) == true:
		return
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		if not claimed.has(mi) and mi.mesh != null:
			out_list.append(mi)
	for child: Node in node.get_children():
		_collect_static_meshes(child, out_list, claimed, inside_occluder)


static func _resolve_material(mi: MeshInstance3D) -> Material:
	if mi.material_override != null:
		return mi.material_override
	if mi.mesh != null and mi.mesh.get_surface_count() > 0:
		return mi.mesh.surface_get_material(0)
	return null
