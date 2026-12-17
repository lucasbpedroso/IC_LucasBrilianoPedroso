%function [] = writeMMot(locOpenSim,time,fname,MoF)
%
% The file is part of matlab MOtion data elaboration TOolbox for
% NeuroMusculoSkeletal applications (MOtoNMS). 
% Copyright (C) 2012-2014 Alice Mantoan, Monica Reggiani
%
% MOtoNMS is free software: you can redistribute it and/or modify it under 
% the terms of the GNU General Public License as published by the Free 
% Software Foundation, either version 3 of the License, or (at your option)
% any later version.
%
% Matlab MOtion data elaboration TOolbox for NeuroMusculoSkeletal applications
% is distributed in the hope that it will be useful, but WITHOUT ANY WARRANTY;
% without even the implied warranty of MERCHANTABILITY or FITNESS FOR A 
% PARTICULAR PURPOSE.  See the GNU General Public License for more details.
%
% You should have received a copy of the GNU General Public License along 
% with MOtoNMS.  If not, see <http://www.gnu.org/licenses/>.
%
% Alice Mantoan, Monica Reggiani
% <ali.mantoan@gmail.com>, <monica.reggiani@gmail.com>

%%
% MoF define o arquivo: M para posições (6). F para forças externas (5).
nFP= 6;
label=generateMotLabels(nFP); %depends on the number of FP

% Initialize 'motion file data matrix' for writing data of interest.
theta_hip_values = [-50:10:50];
theta_knee_values = [-90:10:10];

theta_hip = reshape(theta_hip_values.*ones(length(theta_knee_values),length(theta_hip_values)),length(theta_knee_values)*length(theta_hip_values),1); 
theta_knee = reshape(theta_knee_values'.*ones(1,length(theta_hip_values)),length(theta_knee_values)*length(theta_hip_values),1); 


time = 1:1:length(theta_hip)';

nRows = length(time);
nCols = size(label,2)+1;

motData = zeros(nRows, nCols);

% Write time array to data matrix.
motData(:, 1) = time;

motData(:,8) = theta_hip;                      %hip_flexion_r
motData(:,11) = theta_knee;        %knee_angle_r


% Generate column labels for forces, COPs, and vertical torques taking into
% account that the number of force platforms may change


fname = 'ThetaforCurvesfromMot.mot';

% Open file for writing.
fid = fopen(fname, 'w+');

fprintf('\n------------------------------------------');
fprintf('\n      Printing mot file     ');
fprintf('\n------------------------------------------');
fprintf('\n\n');

if fid == -1
    error(['unable to open ', fname])
end

% Write header.
fprintf(fid, 'Coordinates \n');
fprintf(fid, 'version=1 \n');
fprintf(fid, 'nRows= %d\n', nRows);
fprintf(fid, 'nColumns %d \n', nCols);
fprintf(fid, 'inDegrees=yes\n\n');
fprintf(fid, 'Units are S.I. units (second. meters. Newtons. ...) \n\n');
fprintf(fid, 'Angles are in degrees. \n\n');
fprintf(fid, ' \n\n');
fprintf(fid, 'endheader\n\n');

% Write column labels.
fprintf(fid, 'time');
fprintf(fid,'\t');

for i = 1:nCols-1,
	fprintf(fid, '%20s\t', label{i});
end

% Write data.
for i = 1:nRows
    fprintf(fid, '\n'); 
	for j = 1:nCols
        if j == 1
            fprintf(fid,'%g\t', motData(i));
        else
            fprintf(fid, '%20.8f\t', motData(i, j));
        end
    end
end

fclose(fid);
return;