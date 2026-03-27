function features = compute_mst_features(adj_matrix)
% EXTRACT_MST_FEATURES Extracts graph-theoretical metrics from a Minimum Spanning Tree.

% Input:
%   adj_matrix: [N x N] connectivity matrix (e.g., wPLI)

% Output:
%   features: [1 x (6 + 2*N)] vector containing:
%             [Max_Degree, Leaf_Fraction, Diameter, Mean_Eccentricity, 
%              Max_BC, Tree_Hierarchy, Nodal_Eccentricity, Nodal_BC]

    n_nodes = size(adj_matrix, 1);
    
    % 1. Construct a distance matrix
    % Remove self-connections and handle infinity
    dist_matrix = 1 ./ adj_matrix;
    dist_matrix(isinf(dist_matrix) | eye(n_nodes)) = 0;

    % 2. MST
    G = graph(dist_matrix);
    T = minspantree(G, 'Method', 'sparse');

    % 3. Extract topological indicators
    deg = degree(T);                         % Degree 
    leaf_count = sum(deg == 1);               % Leaf num 
    
    % Calculate the shortest path matrix
    sp_matrix = distances(T, 'Method', 'unweighted'); 
    
    ecc = max(sp_matrix);                     % Eccentricity 
    bc = centrality(T, 'betweenness');        % Betweenness centrality
    
    % 4. Global Metrics 
    max_deg = max(deg);
    leaf_fraction = leaf_count / n_nodes;
    diameter = max(ecc);                      % Diameter 
    mean_ecc = mean(ecc);
    max_bc = max(bc);
    
    % Tree Hierarchy: 
    tree_hierarchy = leaf_count / (2 * (n_nodes - 2) * max_bc);

    % 5. Integrate feature vectors
    features = [max_deg, leaf_fraction, diameter, mean_ecc, max_bc, tree_hierarchy, ecc, bc'];
end