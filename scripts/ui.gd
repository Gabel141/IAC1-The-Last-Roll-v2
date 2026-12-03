extends CanvasLayer

var upgrade1
var upgrade2
var upgrade3

@onready var upgrade1_name = $UpgradeSelection/Upgrade1/UpgradeName
@onready var upgrade1_desc = $UpgradeSelection/Upgrade1/UpgradeDesc
@onready var upgrade1_icon = $UpgradeSelection/Upgrade1/UpgradeIcon

@onready var upgrade2_name = $UpgradeSelection/Upgrade2/UpgradeName
@onready var upgrade2_desc = $UpgradeSelection/Upgrade2/UpgradeDesc
@onready var upgrade2_icon = $UpgradeSelection/Upgrade2/UpgradeIcon

@onready var upgrade3_name = $UpgradeSelection/Upgrade3/UpgradeName
@onready var upgrade3_desc = $UpgradeSelection/Upgrade3/UpgradeDesc
@onready var upgrade3_icon = $UpgradeSelection/Upgrade3/UpgradeIcon


func _show_upgrades():
	
	$UpgradeSelection.show()
	
	match Globals.player_attack_level:
		0:
			upgrade1_desc.text = "Basic Attack \n+5 Damage"
		1:
			upgrade1_desc.text = "Special Attack \nStuns on Hit"
		2:
			upgrade1_desc.text = "Basic Attack \nFaster Attack Speed"
		3:
			upgrade1_desc.text = "Dash \nDash Deals Damage"
		_:
			upgrade1_desc.text = "No Further Upgrades"
	
	match Globals.player_defense_level:
		0:
			upgrade2_desc.text = "HP \n+2 HP"
		1:
			upgrade2_desc.text = "Block \nCan Move while Blocking"
		2:
			upgrade2_desc.text = "Block \nBigger Stun Area"
		3:
			upgrade2_desc.text = "Dodge \nPerfect Dodge Activated"
		_:
			upgrade2_desc.text = "No Further Upgrades"
	
	match Globals.player_utility_level:
		0:
			upgrade3_desc.text = "Jump \nHigher Jumps"
		1:
			upgrade3_desc.text = "Dash \nDash Gives I-frames"
		2:
			upgrade3_desc.text = "Dash \nDash is longer"
		3:
			upgrade3_desc.text = "Dash \n+1 Extra Dash"
		_:
			upgrade3_desc.text = "No Further Upgrades"

func _upgrade_attack():
	if Globals.player_upgrade_point > 0:
		if Globals.player_attack_level < 4:
			Globals.player_upgrade_point -= 1
			Globals.player_attack_level += 1
			_upgrade_complete("Attack", Globals.player_attack_level)

func _upgrade_defense():
	if Globals.player_upgrade_point > 0:
		if Globals.player_defense_level < 4:
			Globals.player_upgrade_point -= 1
			Globals.player_defense_level += 1
			_upgrade_complete("Defense", Globals.player_defense_level)

func _upgrade_utility():
	if Globals.player_upgrade_point > 0:
		if Globals.player_utility_level < 4:
			Globals.player_upgrade_point -= 1
			Globals.player_utility_level += 1
			_upgrade_complete("Utility", Globals.player_utility_level)

func _upgrade_complete(upg_path: String, upg_level: int):
	SignalBus.emit_signal("player_upgrade", upg_path, upg_level)
	$UpgradeSelection.hide()
