clear; clc;

filename = 'vehicle_listings.xlsx';
tbl = readtable(filename);

currentYear = 2026;
tbl.VehicleAge = currentYear - tbl.ModelYear;
tbl.ModelYear = [];

categoricalVars = {'Make', 'Type', 'Rating', 'Drivetrain', 'Transmission'};
for i = 1:length(categoricalVars)
    tbl.(categoricalVars{i}) = categorical(tbl.(categoricalVars{i}));
end

% get rid of rating
tbl.Rating = [];

mdl = stepwiselm(tbl, 'purequadratic', ...
    'ResponseVar', 'Price', ...
    'Lower', 'constant', ...
    'Upper', 'quadratic', ...
    'Verbose', 0);

disp(mdl)

% check nearly normal residuals
%figure;
%plotResiduals(mdl, 'histogram');
%title("");

% check homoscedasticity
%figure;
%plotResiduals(mdl, 'fitted');
%title("");

filename = 'test_cars.xlsx';
testCars = readtable(filename);

testCars.VehicleAge = currentYear - testCars.ModelYear;

% get rid of rating and model year
testCars.Rating = [];
testCars.ModelYear = [];

categoricalVars = {'Make', 'Type', 'Drivetrain', 'Transmission'};
for i = 1:length(categoricalVars)
    testCars.(categoricalVars{i}) = categorical(testCars.(categoricalVars{i}));
end

predictedPrice = predict(mdl, testCars);

fprintf('\nActual Price, Predicted Price, Residual\n');
residuals = zeros(height(testCars), 1);
for i = 1:height(testCars)
    actual = testCars.Price(i);
    predicted = predictedPrice(i);
    res = actual - predicted;
    residuals(i) = res;
    fprintf('Car %d: $%.2f, $%.2f, $%.2f\n', i, actual, predicted, res);
end
