
extends Node
class_name CurrencySystem

signal coins_changed(new_amount: int)
signal coins_earned(amount: int)
signal coins_spent(amount: int)
signal purchase_failed

var coins: int = 0
var lifetime_coins_earned: int = 0

func add_coins(amount: int) -> void:
    if amount <= 0:
        return

    coins += amount
    lifetime_coins_earned += amount

    coins_earned.emit(amount)
    coins_changed.emit(coins)

func spend_coins(amount: int) -> bool:
    if amount <= 0:
        return false

    if coins < amount:
        purchase_failed.emit()
        return false

    coins -= amount

    coins_spent.emit(amount)
    coins_changed.emit(coins)

    return true

func can_afford(amount: int) -> bool:
    return amount > 0 and coins >= amount

func get_balance() -> int:
    return coins

func get_lifetime_earned() -> int:
    return lifetime_coins_earned

func reset_coins() -> void:
    coins = 0
    lifetime_coins_earned = 0
    coins_changed.emit(coins)
