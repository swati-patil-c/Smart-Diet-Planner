function diet_planner_gui

clc; clear;

% Load FIS
fis = readfis('Smart_diet_Planner_v2.fis');

% -------- WINDOW --------
fig = uifigure('Name','Smart Diet Planner',...
    'Position',[100 100 1100 650],...
    'Color','white');

% Title
uilabel(fig,'Text','SMART DIET PLANNER',...
    'FontSize',20,'FontWeight','bold',...
    'Position',[400 610 300 30],...
    'FontColor','k');

% -------- INPUT PANEL --------
panel = uipanel(fig,'Title','Enter Details',...
    'Position',[20 300 250 300]);

obesity_dd = uidropdown(panel,'Items',{'No','Yes'},'Position',[120 220 100 22]);
diabetes_dd = uidropdown(panel,'Items',{'No','Yes'},'Position',[120 180 100 22]);
weight_edit = uieditfield(panel,'numeric','Limits',[40 80],'Value',60,'Position',[120 140 100 22]);
energy_edit = uieditfield(panel,'numeric','Limits',[1000 2600],'Value',1800,'Position',[120 100 100 22]);

uilabel(panel,'Text','Obesity','Position',[10 220 100 22],'FontColor','w');
uilabel(panel,'Text','Diabetes','Position',[10 180 100 22],'FontColor','w');
uilabel(panel,'Text','Weight','Position',[10 140 100 22],'FontColor','w');
uilabel(panel,'Text','Energy','Position',[10 100 100 22],'FontColor','w');

% -------- BUTTONS (stacked vertically) --------
btn = uibutton(fig,'Text','Generate Diet',...
    'Position',[60 250 150 30],...
    'ButtonPushedFcn',@(btn,event) generate());

download_btn = uibutton(fig,'Text','Download Report',...
    'Position',[60 200 150 30],...
    'ButtonPushedFcn',@(btn,event) downloadReport());

% -------- TAB GROUP --------
tgroup = uitabgroup(fig,'Position',[300 50 750 550]);

% Tab 1 - Charts
tab1 = uitab(tgroup,'Title','Charts');
ax1 = uiaxes(tab1,'Position',[20 250 350 250]); title(ax1,'Macronutrients','Color','w');
ax2 = uiaxes(tab1,'Position',[400 250 300 250]); title(ax2,'Distribution','Color','w');

% Tab 2 - Live Trend
tab2 = uitab(tgroup,'Title','Live Trend');
ax3 = uiaxes(tab2,'Position',[20 50 650 400]); title(ax3,'Live Trend','Color','w');

% Tab 3 - Detailed Diet Report
tab3 = uitab(tgroup,'Title','Detailed Diet Report');
output_area = uitextarea(tab3,'Position',[10 10 710 500],'FontName','Courier New','Editable','off');



% -------- HISTORY & COLORS --------
history = [];
colors = [0.2 0.6 0.8; 0.8 0.3 0.3; 0.3 0.8 0.3]; % Carbs, Protein, Fat

% ================= GENERATE FUNCTION =================
function generate()
    obesity_val = strcmp(obesity_dd.Value,'Yes');
    diabetes_val = strcmp(diabetes_dd.Value,'Yes');
    weight_val = weight_edit.Value;
    energy_val = energy_edit.Value;

    warnState = warning('off','fuzzy:evalfis:NoRuleFired');
    out = evalfis(fis,[obesity_val diabetes_val weight_val energy_val]);
    warning(warnState);

    if any(isnan(out)), out = [55 14 30 4]; end
    carbs = out(1); protein = out(2); fat = out(3); fruits = out(4);

    % -------- BAR GRAPH --------
    cla(ax1);
    b = bar(ax1,[carbs protein fat],'FaceColor','flat');
    b.CData = colors;
    ax1.XTickLabel = {'Carbs','Protein','Fat'};
    title(ax1,'Macronutrients','Color','w');
    ylabel(ax1,'Percentage / Servings','Color','w');

    % -------- PIE CHART --------
    cla(ax2);
    values = [carbs protein fat]; values(values==0)=eps;
    p = pie(ax2,values,{'Carbs','Protein','Fat'});
    h = findobj(p,'Type','Patch');
    title(ax2,'Distribution','Color','w');
    for i = 1:length(h)
        h(i).FaceColor = colors(i,:);
    end

    % -------- LINE GRAPH (Live Trend) --------
    history = [history; carbs protein fat];
    cla(ax3);
    t = 1:size(history,1); hold(ax3,'on');
    plot(ax3,t,history(:,1),'LineWidth',2,'Color',colors(1,:));
    plot(ax3,t,history(:,2),'LineWidth',2,'Color',colors(2,:));
    plot(ax3,t,history(:,3),'LineWidth',2,'Color',colors(3,:));
    hold(ax3,'off');
    legend(ax3,{'Carbs','Protein','Fat'});
    title(ax3,'Live Trend','Color','w');
    xlabel(ax3,'Entries','Color','w');
    ylabel(ax3,'Percentage / Servings','Color','w'); grid(ax3,'on');

    % -------- FULL REPORT TEXT --------
    report_text = {
        '========== DIET OUTPUT =========='
        sprintf('Carbohydrates : %.2f %%',carbs)
        sprintf('Protein       : %.2f %%',protein)
        sprintf('Fat           : %.2f %%',fat)
        sprintf('Fruits        : %.2f servings',fruits)
        ''
        '========== MULTIPLE INTERPRETATIONS =========='
    };

    % Add interpretations
    if carbs < 52
        if diabetes_val, report_text{end+1} = 'Carbohydrates: Low → Essential for blood sugar control';
        elseif obesity_val, report_text{end+1} = 'Carbohydrates: Low → Helps in weight reduction';
        else, report_text{end+1} = 'Carbohydrates: Low → Suitable for low-energy diet'; end
    elseif carbs <= 58, report_text{end+1} = 'Carbohydrates: Moderate → Balanced energy intake';
    else, report_text{end+1} = 'Carbohydrates: High → Suitable for high energy needs'; end

    if protein < 10
        report_text{end+1} = 'Protein: Low → Not sufficient for body needs';
    elseif protein <= 18
        report_text{end+1} = 'Protein: Moderate → Balanced intake';
    else
        if obesity_val, report_text{end+1} = 'Protein: High → Helps fat loss and muscle preservation';
        elseif diabetes_val, report_text{end+1} = 'Protein: High → Helps control blood sugar levels';
        else, report_text{end+1} = 'Protein: High → Supports muscle growth'; end
    end

    if fat < 24
        report_text{end+1} = 'Fat: Low → Good for obesity control';
    elseif fat <= 36
        report_text{end+1} = 'Fat: Moderate → Balanced fat intake';
    else
        report_text{end+1} = 'Fat: High → Risky, reduce fat intake';
    end

    if fruits < 3
        report_text{end+1} = 'Fruits: Low → Increase intake for vitamins';
    elseif fruits <= 5
        report_text{end+1} = 'Fruits: Moderate → Adequate intake';
    else
        report_text{end+1} = 'Fruits: High → Excellent vitamin and fiber intake';
    end

    % Health, weight, energy, final recommendation
    report_text{end+1} = '';
    report_text{end+1} = '== HEALTH ANALYSIS ==';
    if obesity_val, report_text{end+1} = 'Obesity detected → Reduce fat & carbohydrate intake';
    else, report_text{end+1} = 'No obesity → Normal fat intake allowed'; end
    if diabetes_val, report_text{end+1} = 'Diabetes detected → Strict carbohydrate control required';
    else, report_text{end+1} = 'No diabetes → Flexible carbohydrate intake'; end

    report_text{end+1} = '';
    report_text{end+1} = '== WEIGHT ANALYSIS ==';
    if weight_val < 50, report_text{end+1} = 'Underweight → Increase protein and calorie intake';
    elseif weight_val <= 70, report_text{end+1} = 'Normal weight → Maintain balanced diet';
    else, report_text{end+1} = 'Overweight → Reduce fat and calorie intake'; end

    report_text{end+1} = '';
    report_text{end+1} = '== ENERGY ANALYSIS ==';
    if energy_val < 1500, report_text{end+1} = 'Low energy → Lower carbohydrate requirement';
    elseif energy_val <= 2200, report_text{end+1} = 'Moderate energy → Balanced carbohydrate intake';
    else, report_text{end+1} = 'High energy → Increased carbohydrate requirement'; end

    report_text{end+1} = '';
    report_text{end+1} = '========== FINAL DIET RECOMMENDATION ==========';

    if weight_val < 50
        report_text{end+1} = 'High-protein, high-calorie diet for weight gain';
    elseif obesity_val && diabetes_val
        report_text{end+1} = 'Strict low-carb & low-fat diet recommended';
    elseif obesity_val
        report_text{end+1} = 'Low-fat, controlled-carb diet for weight reduction';
    elseif diabetes_val
        report_text{end+1} = 'Low-carb, sugar-controlled diet';
    elseif energy_val > 2200
        report_text{end+1} = 'High-energy diet with increased carbohydrates';
    else
        report_text{end+1} = 'Balanced healthy diet recommended';
    end

    output_area.Value = report_text;  % Show report in Tab 3
end

% ================= DOWNLOAD REPORT FUNCTION =================
    function downloadReport()
    % Fetch inputs
    obesity_val = strcmp(obesity_dd.Value,'Yes');
    diabetes_val = strcmp(diabetes_dd.Value,'Yes');
    weight_val = weight_edit.Value;
    energy_val = energy_edit.Value;

    % Evaluate FIS
    warnState = warning('off','fuzzy:evalfis:NoRuleFired');
    out = evalfis(fis,[obesity_val diabetes_val weight_val energy_val]);
    warning(warnState);

    if any(isnan(out)), out = [55 14 30 4]; end
    carbs = out(1); protein = out(2); fat = out(3); fruits = out(4);

    % Generate bar graph image (optional, just for reference in report)
    f = figure('Visible','off');
    b = bar([carbs protein fat],'FaceColor','flat');
    b.CData = colors;
    set(gca,'XTickLabel',{'Carbs','Protein','Fat'});
    ylabel('Percentage / Servings');
    title('Macronutrient Distribution');
    graph_file = [tempname '.png'];
    saveas(f,graph_file);
    close(f);

    % Ask user where to save
    [file,path] = uiputfile('Diet_Report.txt','Save Diet Report As');
    if isequal(file,0), return; end
    fid = fopen(fullfile(path,file),'w');

    % ---------- WRITE FULL REPORT ----------
    fprintf(fid,'========== DIET OUTPUT ==========\n');
    fprintf(fid,'Carbohydrates : %.2f %%\n',carbs);
    fprintf(fid,'Protein       : %.2f %%\n',protein);
    fprintf(fid,'Fat           : %.2f %%\n',fat);
    fprintf(fid,'Fruits        : %.2f servings\n\n',fruits);

    fprintf(fid,'========== MULTIPLE INTERPRETATIONS ==========\n');
    if carbs < 52
        if diabetes_val, fprintf(fid,'Carbohydrates: Low → Essential for blood sugar control\n');
        elseif obesity_val, fprintf(fid,'Carbohydrates: Low → Helps in weight reduction\n');
        else, fprintf(fid,'Carbohydrates: Low → Suitable for low-energy diet\n'); end
    elseif carbs <= 58, fprintf(fid,'Carbohydrates: Moderate → Balanced energy intake\n');
    else, fprintf(fid,'Carbohydrates: High → Suitable for high energy needs\n'); end

    if protein < 10
        fprintf(fid,'Protein: Low → Not sufficient for body needs\n');
    elseif protein <= 18
        fprintf(fid,'Protein: Moderate → Balanced intake\n');
    else
        if obesity_val, fprintf(fid,'Protein: High → Helps fat loss and muscle preservation\n');
        elseif diabetes_val, fprintf(fid,'Protein: High → Helps control blood sugar levels\n');
        else, fprintf(fid,'Protein: High → Supports muscle growth\n'); end
    end

    if fat < 24
        fprintf(fid,'Fat: Low → Good for obesity control\n');
    elseif fat <= 36
        fprintf(fid,'Fat: Moderate → Balanced fat intake\n');
    else
        fprintf(fid,'Fat: High → Risky, reduce fat intake\n');
    end

    if fruits < 3
        fprintf(fid,'Fruits: Low → Increase intake for vitamins\n');
    elseif fruits <= 5
        fprintf(fid,'Fruits: Moderate → Adequate intake\n');
    else
        fprintf(fid,'Fruits: High → Excellent vitamin and fiber intake\n');
    end

    % Health, weight, energy, final recommendation
    fprintf(fid,'\n== HEALTH ANALYSIS ==\n');
    if obesity_val, fprintf(fid,'Obesity detected → Reduce fat & carbohydrate intake\n');
    else, fprintf(fid,'No obesity → Normal fat intake allowed\n'); end
    if diabetes_val, fprintf(fid,'Diabetes detected → Strict carbohydrate control required\n');
    else, fprintf(fid,'No diabetes → Flexible carbohydrate intake\n'); end

    fprintf(fid,'\n== WEIGHT ANALYSIS ==\n');
    if weight_val < 50, fprintf(fid,'Underweight → Increase protein and calorie intake\n');
    elseif weight_val <= 70, fprintf(fid,'Normal weight → Maintain balanced diet\n');
    else, fprintf(fid,'Overweight → Reduce fat and calorie intake\n'); end

    fprintf(fid,'\n== ENERGY ANALYSIS ==\n');
    if energy_val < 1500, fprintf(fid,'Low energy → Lower carbohydrate requirement\n');
    elseif energy_val <= 2200, fprintf(fid,'Moderate energy → Balanced carbohydrate intake\n');
    else, fprintf(fid,'High energy → Increased carbohydrate requirement\n'); end

    fprintf(fid,'\n========== FINAL DIET RECOMMENDATION ==========\n');
    if weight_val < 50
        fprintf(fid,'High-protein, high-calorie diet for weight gain\n');
    elseif obesity_val && diabetes_val
        fprintf(fid,'Strict low-carb & low-fat diet recommended\n');
    elseif obesity_val
        fprintf(fid,'Low-fat, controlled-carb diet for weight reduction\n');
    elseif diabetes_val
        fprintf(fid,'Low-carb, sugar-controlled diet\n');
    elseif energy_val > 2200
        fprintf(fid,'High-energy diet with increased carbohydrates\n');
    else
        fprintf(fid,'Balanced healthy diet recommended\n');
    end

    fprintf(fid,'\n[Bar graph saved as image: %s]\n',graph_file);

    fclose(fid);
    uialert(fig,'Report saved successfully!','Success');
    end


% show rule

end