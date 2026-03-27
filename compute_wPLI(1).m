function wpli_matrix = compute_wPLI(data)
% COMPUTE_WPLI Calculates the Weighted Phase Lag Index (wPLI) for EEG data.

% Input:
%   data: [Channels x Time x Epochs] matrix (double precision)

% Output:
%   wpli_matrix: [Channels x Channels x Epochs] matrix

    [n_chan, n_time, n_epochs] = size(data);
    wpli_matrix = zeros(n_chan, n_chan, n_epochs);
    
    % Eliminate edge effects
    trim_pts = floor(n_time * 0.1);
    time_idx = (trim_pts + 1) : (n_time - trim_pts);

    for e = 1:n_epochs
        % Hilbert Transform
        analytic_signal = hilbert(double(data(:, time_idx, e))')'; 
        
        for i = 1:n_chan
            for j = (i+1):n_chan
                % Imaginary part of cross-spectrum
                cross_spec_imag = imag(analytic_signal(i,:) .* conj(analytic_signal(j,:)));
                
                % |mean(imag)| / mean(|imag|
                num = abs(mean(cross_spec_imag));
                den = mean(abs(cross_spec_imag));
                
                if den ~= 0
                    val = num / den;
                    wpli_matrix(i, j, e) = val;
                    wpli_matrix(j, i, e) = val;
                end
            end
        end
    end
end