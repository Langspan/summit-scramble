## Every number that changes how driving feels. The debug menu edits a live
## instance of this; good values get copied back into the defaults here.
## Defaults are from driving prototype A ("Real-ish"), our favorite.
## Slider ranges stop where the truck stops being drivable (tests/test_red_team.gd).
class_name VehicleTuning
extends Resource

@export_range(50.0, 2000.0) var engine_force: float = 450.0
@export_range(0.0, 200.0) var brake_force: float = 40.0
@export_range(0.1, 10.0) var wheel_grip: float = 2.5
@export_range(5.0, 80.0) var suspension_stiffness: float = 45.0
@export_range(0.1, 1.0) var suspension_travel: float = 0.25
@export_range(0.0, 4.0) var damping: float = 3.0
@export_range(100.0, 1200.0) var mass: float = 400.0
@export_range(0.0, 1.5) var center_of_mass_height: float = 0.4
@export_range(0.0, 50.0) var air_spin_torque: float = 6.0
@export_range(2.0, 30.0) var camera_distance: float = 11.0
@export_range(0.0, 15.0) var camera_height: float = 2.5
