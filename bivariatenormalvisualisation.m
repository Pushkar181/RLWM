% Define mean and covariance
mu = [0 0];
Sigma = [1 0.8; 0.8 1];  % Positive correlation

% Generate a grid over which to evaluate the PDF
x1 = linspace(-3, 3, 100);
x2 = linspace(-3, 3, 100);
[X1, X2] = meshgrid(x1, x2);
X = [X1(:) X2(:)];

% Evaluate the bivariate normal PDF
pdf_vals = mvnpdf(X, mu, Sigma);
PDF = reshape(pdf_vals, length(x1), length(x2));

% Plot the surface
figure;
surf(X1, X2, PDF, 'EdgeColor', 'none');
xlabel('X'); ylabel('Y'); zlabel('PDF');
title('Bivariate Normal Distribution Surface');
colormap parula;
view(45, 30);

% Contour plot
figure;
contour(X1, X2, PDF, 10);
xlabel('X'); ylabel('Y');
title('Bivariate Normal Distribution Contour');
axis equal;
