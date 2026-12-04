%% READ DATA %%%
addpath(genpath(pwd));

data_folder = "folder_name"; % this folder should contain the dlc csv output files 
fileinfo = dir(fullfile(data_folder, '*.csv'));
framerate = 8; % changable value for the framerate of the video
tail_thr = 2; % This is the baseline displacement for the tail, it is a changable value

data_name={};
for i = 1:size(fileinfo,1)
    data_name = [data_name; fileinfo(i).name];
end

%% INITIAL SETTING
body_parts = {
    'Nose', 2, 3;
    'Left Ear', 5, 6;
    'Right Ear', 8, 9;
    'Neck', 11, 12;
    'Body Center', 14, 15;
    'Tailbase', 17, 18
    };


%%
for num = 1:length(data_name)
    %% DATA IMPORT
    data_num = importdata(fullfile(data_folder, data_name{num}));
    cur_data = data_num.data;
    post_change_all = zeros(length(cur_data)-1,6);
    f_ratio_all = zeros([1,length(data_name)]);

    %%

    for i = 1:size(body_parts, 1)
        part_name = body_parts{i, 1};
        x_col = body_parts{i, 2};
        y_col = body_parts{i, 3};

        post_x = cur_data(:, x_col);
        post_y = cur_data(:, y_col);

        post_change = zeros(1, length(post_x) - 1);
        for j = 2:length(post_x)
            post_change(j-1) = sqrt((post_x(j) - post_x(j-1)).^2 + (post_y(j) - post_y(j-1)).^2);
        end

        post_change = post_change';
        post_change_all(:,i) = post_change;
        post_change = post_change(post_change < 100);
    end

    %% Determine the THRESHOLD and Weight of each bodypart
    tailbase = post_change_all(:,6);
    % Hard margin
    tail_2_num = length(tailbase(tailbase < tail_thr)); % find the number of data smaller than 2-pixel tailbase change
    tail_sort = sort(tailbase);
    tail_mean = mean(tail_sort(1:tail_2_num));


    % get the mean of differnt body parts (esp at the tailbase 2-pixel)
    bp_mean_all = [0 0 0 0 0 0];
    bp_ratio_all = [0 0 0 0 0 0]; % got the ratio for mean of bp/tail_base
    bp_thr_all = [0 0 0 0 0 0];


    for i = 1:size(body_parts, 1)
        bp = post_change_all(:,i);
        bp_sort = sort(bp);
        bp_mean = mean(bp_sort(1:tail_2_num));
        bp_mean_all(i) = bp_mean;
        bp_ratio = bp_mean/tail_mean;
        bp_ratio_all(i) = bp_ratio;
        bp_thr = tail_thr*bp_ratio;
        bp_thr_all(i) = bp_thr;
    end


    %% Find time points with freeze/non-freeze
    t = length(cur_data(:,1))-1;


    t_real = 0:1/framerate:t/framerate; % in second
    t_real_plot = t_real(2:end);

    bp_f_all = zeros(length(post_change_all),6);
    for i = 1:size(body_parts, 1)
        body_f = post_change_all(:,i) < bp_thr_all(i);
        bp_f_all(:,i) = body_f;
    end
    % add criteria of ear differences
    left_ear = post_change_all(:,2);
    right_ear = post_change_all(:,3);
    diff_left_right = left_ear - right_ear;


    %
    non_freeze_point = any(bp_f_all == 0, 2); % decide if that row has 0
    bp_f_all(non_freeze_point, :) = 0;
    bp_f_all(abs(diff_left_right)<0.05, :) = 1; % add ear relative position as criteria
    f_point = bp_f_all(:, 1);

    f_num = sum(f_point(:) == 1); % 1 = freeze
    f_ratio = f_num/length(f_point); % calculate the ratio of freezing

    %% GET PLOT
    plot(t_real_plot,f_point)
    t_min = seconds(t_real_plot);
    t_min.Format = 'mm:ss';
    f = figure;
    f.Position = [100   100   2000   40];
    area(t_min,f_point,"LineStyle","none")
    f_ratio_all(num) = f_ratio;

    %% OUTPUT
    indexColumn = (1:size(f_point, 1))';
    timeColumn = indexColumn/framerate;
    f_matrix = [indexColumn f_point timeColumn];

    cleaned_name = [data_name{num}(1:end-4) '_output.csv'];

    writematrix(f_matrix, cleaned_name)

end
