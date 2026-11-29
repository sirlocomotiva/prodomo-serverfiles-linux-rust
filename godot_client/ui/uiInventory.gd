class_name uiInventory
## Port of `client/root/uiinventory.py`.

const CostumeWindow = preload("res://ui/uiInventory/costume_window.gd") # uiinventory.py:44
const BeltInventoryWindow = preload("res://ui/uiInventory/belt_inventory_window.gd") # uiinventory.py:154
const SideBarInventoryWindow = preload("res://ui/uiInventory/side_bar_inventory_window.gd") # uiinventory.py:492
const InventoryWindow = preload("res://ui/uiInventory/inventory_window.gd") # uiinventory.py:553

const ITEM_MALL_BUTTON_ENABLE: bool = true
const ITEM_FLAG_APPLICABLE: int = 1 << 14
