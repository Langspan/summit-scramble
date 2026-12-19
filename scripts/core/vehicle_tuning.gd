## Every number that changes how driving feels. The debug menu edits a live
## instance of this; good values get copied back into the .tres file.
class_name VehicleTuning
extends Resource

@export_range(50.0, 2000.0) var engine_force: float = 400.0
@export_range(0.0, 200.0) var brake_force: float = 40.0
@export_range(0.1, 10.0) var wheel_grip: float = 2.5
@export_range(5.0, 200.0) var suspension_stiffness: float = 40.0
@export_range(0.0, 1.0) var suspension_travel: float = 0.3
@export_range(0.0, 5.0) var damping: float = 1.5
@export_range(100.0, 3000.0) var mass: float = 400.0
@export_range(0.0, 50.0) var air_spin_torque: float = 10.0
@export_range(2.0, 30.0) var camera_distance: float = 9.0
@export_range(0.0, 15.0) var camera_height: float = 3.0
