export interface RecipeIngredient {
  name: string;
}

export interface Recipe {
  id: number;
  name: string;
  kind: string;
  time: string;
  difficulty: string;
  servings: string;
  ingredients: RecipeIngredient[];
  steps: string[];
}
