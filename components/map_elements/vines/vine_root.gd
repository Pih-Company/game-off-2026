class_name VineRoot
extends Node2D

@export var segment_width_px: float = 10.0
@export var segment_length_px: float = 100.0
@export var num_segments: int = 2
@export var starting_force_strength = 100.0

@export var color: Color = Color.GREEN
@export var energy_cost: float = 10.0

var segments: Node2D
var joints: Node2D


func recreate_vine() -> void:
    clear_vine()

    # Create root segment
    var root_segment: StaticBody2D = StaticBody2D.new()
    var root_segment_collider: CollisionShape2D = CollisionShape2D.new()
    var root_segment_collider_shape: Shape2D = CircleShape2D.new()
    root_segment_collider_shape.radius = 1.0
    root_segment_collider.shape = root_segment_collider_shape
    root_segment.add_child(root_segment_collider)
    root_segment.collision_mask = 0  # Disable all collisions
    root_segment.collision_layer = 0  # Disable all collisions
    segments.add_child(root_segment)

    var prev_segment: PhysicsBody2D = root_segment

    # Create segments and joints
    var joint: PinJoint2D
    var segment: RigidBody2D
    var hold: GrabbableHold
    var collider: CollisionShape2D
    var collider_shape: Shape2D
    var mesh: MeshInstance2D
    var mesh_shape: Mesh
    for i in range(num_segments):
        # Create collision shape
        collider = CollisionShape2D.new()
        collider_shape = RectangleShape2D.new()
        collider_shape.size = Vector2(segment_width_px, segment_length_px)
        collider.shape = collider_shape

        # Create mesh
        mesh = MeshInstance2D.new()
        mesh_shape = BoxMesh.new()
        mesh_shape.size = Vector3(segment_width_px, segment_length_px, 1.0)
        mesh.mesh = mesh_shape

        # Create segment
        segment = RigidBody2D.new()
        segment.add_child(collider)
        segment.add_child(mesh)
        segment.position.y = i * segment_length_px + 0.5 * segment_length_px  # Half a segment of offset
        segment.set_collision_layer_value(1, false)

        # Create hold
        hold = GrabbableHold.new()
        hold.color = color
        hold.energy_cost = energy_cost
        hold.set_collision_mask_value(1, true)
        hold.set_collision_mask_value(2, true)
        hold.set_collision_mask_value(3, true)
        hold.set_collision_mask_value(4, true)
        hold.add_child(collider.duplicate())
        hold.physics_body = segment
        segment.add_child(hold)

        # Create joint
        joint = PinJoint2D.new()
        joint.position.y = i * segment_length_px
        joint.softness = 0.0

        # Register segment and joint
        segments.add_child(segment)
        joints.add_child(joint)

        # Set joint paths
        joint.node_a = "../../%s/%s" % [segments.name, prev_segment.name]
        joint.node_b = "../../%s/%s" % [segments.name, segment.name]

        segment.apply_central_impulse(Vector2(starting_force_strength * randf(), 0.0))
        prev_segment = segment


func clear_vine() -> void:
    for container: Node2D in [segments, joints]:
        for child in container.get_children():
            container.remove_child(child)
            child.queue_free()


func _ready() -> void:
    segments = Node2D.new()
    segments.name = "Segments"

    joints = Node2D.new()
    joints.name = "Joints"

    add_child(segments)
    add_child(joints)

    recreate_vine()
