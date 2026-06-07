clc;
clear;

% Load FIS file
fis = readfis('Smart_diet_Planner_v2.fis');

% -------- USER INPUT --------
disp('Enter the following details:');

obesity = input('Obesity (0 = No, 1 = Yes): ');
diabetes = input('Diabetes (0 = No, 1 = Yes): ');
weight = input('Weight (40–80 kg): ');
energy = input('Energy Expenditure (1000–2600 kcal): ');

% -------- INPUT VALIDATION --------
if ~ismember(obesity,[0 1])
    error('Obesity must be 0 or 1');
end

if ~ismember(diabetes,[0 1])
    error('Diabetes must be 0 or 1');
end

if weight < 40 || weight > 80
    error('Weight must be between 40 and 80');
end

if energy < 1000 || energy > 2600
    error('Energy must be between 1000 and 2600');
end

% -------- EVALUATION --------
input_values = [obesity diabetes weight energy];
output = evalfis(fis, input_values);

carbs = output(1);
protein = output(2);
fat = output(3);
fruits = output(4);

% -------- OUTPUT DISPLAY --------
fprintf('\n========== DIET OUTPUT ==========\n');
fprintf('Carbohydrates : %.2f %%\n', carbs);
fprintf('Protein       : %.2f %%\n', protein);
fprintf('Fat           : %.2f %%\n', fat);
fprintf('Fruits        : %.2f servings\n\n', fruits);

% -------- INTERPRETATIONS --------
disp('========== MULTIPLE INTERPRETATIONS ==========');

%  Carbohydrates (condition-aware)
if carbs < 52
    if diabetes == 1
        disp('Carbohydrates: Low → Essential for blood sugar control');
    elseif obesity == 1
        disp('Carbohydrates: Low → Helps in weight reduction');
    else
        disp('Carbohydrates: Low → Suitable for low-energy diet');
    end
elseif carbs <= 58
    disp('Carbohydrates: Moderate → Balanced energy intake');
else
    disp('Carbohydrates: High → Suitable for high energy needs');
end

% Protein (smart logic)
if protein < 10
    disp('Protein: Low → Not sufficient for body needs');
elseif protein <= 18
    disp('Protein: Moderate → Balanced intake');
else
    if obesity == 1
        disp('Protein: High → Helps fat loss and muscle preservation');
    elseif diabetes == 1
        disp('Protein: High → Helps control blood sugar levels');
    else
        disp('Protein: High → Supports muscle growth');
    end
end

%  Fat
if fat < 24
    disp('Fat: Low → Good for obesity control');
elseif fat <= 36
    disp('Fat: Moderate → Balanced fat intake');
else
    disp('Fat: High → Risky, reduce fat intake');
end

%  Fruits
if fruits < 3
    disp('Fruits: Low → Increase intake for vitamins');
elseif fruits <= 5
    disp('Fruits: Moderate → Adequate intake');
else
    disp('Fruits: High → Excellent vitamin and fiber intake');
end

fprintf('\n');

% -------- HEALTH ANALYSIS --------
disp('== HEALTH ANALYSIS ==');

if obesity == 1
    disp(' Obesity detected → Reduce fat & carbohydrate intake');
else
    disp(' No obesity → Normal fat intake allowed');
end

if diabetes == 1
    disp('Diabetes detected → Strict carbohydrate control required');
else
    disp('No diabetes → Flexible carbohydrate intake');
end

fprintf('\n');

% -------- WEIGHT ANALYSIS --------
disp('== WEIGHT ANALYSIS ==');

if weight < 50
    disp('Underweight → Increase protein and calorie intake');
elseif weight <= 70
    disp('Normal weight → Maintain balanced diet');
else
    disp('Overweight → Reduce fat and calorie intake');
end

fprintf('\n');

% -------- ENERGY ANALYSIS --------
disp('== ENERGY ANALYSIS ==');

if energy < 1500
    disp('Low energy → Lower carbohydrate requirement');
elseif energy <= 2200
    disp('Moderate energy → Balanced carbohydrate intake');
else
    disp('High energy → Increased carbohydrate requirement');
end

fprintf('\n');

% -------- FINAL RECOMMENDATION --------
disp('========== FINAL DIET RECOMMENDATION ==========');

if weight < 50
    disp('High-protein, high-calorie diet for weight gain');

elseif obesity == 1 && diabetes == 1
    disp('Strict low-carb & low-fat diet recommended');

elseif obesity == 1
    disp('Low-fat, controlled-carb diet for weight reduction');

elseif diabetes == 1
    disp('Low-carb, sugar-controlled diet');

elseif energy > 2200
    disp('High-energy diet with increased carbohydrates');

else
    disp('Balanced healthy diet recommended');
end