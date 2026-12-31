class_name RecipeCatalog
extends RefCounted

const FORGE: Array[RecipeDefinition] = [
	preload("res://resources/recipes/copper_ingot.tres"),
	preload("res://resources/recipes/iron_ingot.tres"),
	preload("res://resources/recipes/gold_ingot.tres"),
	preload("res://resources/recipes/steel.tres"),
]
const COMPASS: RecipeDefinition = preload("res://resources/recipes/compass.tres")


static func find(recipe_id: StringName) -> RecipeDefinition:
	for recipe: RecipeDefinition in FORGE:
		if recipe.id == recipe_id:
			return recipe
	return null
