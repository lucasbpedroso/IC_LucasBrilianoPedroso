function muscles = getVelocityCurvesfromMot(myModel, muscles, vel)

import org.opensim.modeling.*      % Import OpenSim Libraries

%opensimModel = Model('GuidoPena_Scaled.osim');


%% Import the file
newData1 = importdata('ThetaforCurvesfromMot.mot');

% Create new variables in the base workspace from those fields.
vars = fieldnames(newData1);
for i = 1:length(vars)
    %assignin('caller', vars{i}, newData1.(vars{i}));
    eval( [vars{i} '= newData1.' vars{i} ';']);
end


% Take out the time colomn from the data
[nFrames nCoord] = size(data);
if ~isempty( strmatch( 'time', char(colheaders(1)) ) )
    colheaders(:,1) = [];
    data(:,1) = [];
end
[nFrames nCoords] = size(data);

%%

% list of muscle name's from the input structure
MuscNames = fieldnames(muscles);
for ii = 1 : length(MuscNames)

    % Get the muscle that is needed
    myForce = myModel.getMuscles().get(char(MuscNames(ii)));
    % Get the muscleType of that myForce
    muscleType = char(myForce.getConcreteClassName);
    % Get a reference to the concrete muscle class in the model
    eval([char(MuscNames(ii)) ' = ' muscleType '.safeDownCast(myForce);'])
    % Display the muscle name
    %display(char(myMuscle))

end

% generate a fresh state
s =  myModel.initSystem();

for k=1:nFrames
    for i=1:length(vel)

        % Loop through and updated the model coordinate value's
        for j = 1 : myModel.updCoordinateSet.getSize
            updCoord = myModel.updCoordinateSet.get( j-1 );
            updCoord.setValue(s,  (pi/180)*(data(k, j )) );
            updCoord.setSpeedValue(s, vel(i) );
        end


        for ii = 1 : length(MuscNames)



            %a(k,ii)
            %ii

            eval([char(MuscNames(ii)) '.setActivation( s, 1 );']);
            eval([char(MuscNames(ii)) '.setDefaultFiberLength( 0.01 );']);
            eval([char(MuscNames(ii)) '.setFiberLength( s, 0.01 );']);


        end

        % Equilibrate the forces from the activation
        myModel.equilibrateMuscles( s );


        for ii = 1 : length(MuscNames)

            eval([char(MuscNames(ii)) '_ForceVelocity(i,k) = ' char(MuscNames(ii)) '.getForceVelocityMultiplier(s);']);


        end
    end
end

for ii = 1 : length(MuscNames)

    eval(['muscles.' char(MuscNames(ii)) '.ForceVelocity = mean(' char(MuscNames(ii)) '_ForceVelocity'');']);

    eval(['muscles.' char(MuscNames(ii)) '.ForceVelocity_M = (' char(MuscNames(ii)) '_ForceVelocity'');']);
end


return