%% Phase 1 - Organic Rankine Cycle (ORC) - Renewable Energy (Dr. Bijarchi)
%  Name: Reza Barzegar
%  Fluids: R245fa (base), R600a (ISOBUTAN), n-Pentane, R134a
%  Units in code: T [K], P [kPa], h [kJ/kg], s [kJ/kg.K], power [kW]
%  Requires REFPROP 9.x plus refpropm.m, rp_proto.m, rp_proto64.m in this folder.

clc; clear; close all;

par.T1C   = 35;            
par.TevC  = 80;            
par.dTsh  = 10;            
par.Qin   = 100;           
par.T0    = 25  + 273.15;  
par.TH    = 120 + 273.15;  
par.TL    = 25  + 273.15;  
par.T4C_base = 58.61;      

fluids = {'R245FA','ISOBUTAN','PENTANE','R134A'};  
names  = {'R245fa','R600a','n-Pentane','R134a'};

R = cell(1,4);

R{1} = orc_cycle(fluids{1}, par, []);
etaT = R{1}.etaT;

fprintf('\nTurbine isentropic efficiency (from base fluid) = %.4f\n', etaT);

for k = 2:4
    R{k} = orc_cycle(fluids{k}, par, etaT);
end

for k = 1:4
    print_cycle(R{k}, names{k});
end


fprintf('\n%-10s %8s %12s %10s %10s\n', ...
    'Fluid', 'BWR[%]', 'Vdot4[m3/s]', 'Tm_add[K]', 'Tm_rej[K]');

for k = 1:4
    r = R{k};

    BWR   = r.Wp/r.Wt*100;              
    Vdot4 = r.mdot*r.v4;                
    Tadd  = par.Qin/(r.mdot*(r.s3-r.s2));
    Trej  = r.Qout/(r.mdot*(r.s4-r.s1));

    fprintf('%-10s %8.2f %12.4f %10.2f %10.2f\n', ...
        names{k}, BWR, Vdot4, Tadd, Trej);
end


figure('Color','w');

Xd = cell2mat(cellfun(@(r) ...
    [r.Xd_ev r.Xd_t r.Xd_c r.Xd_p], ...
    R(:), 'UniformOutput', false));

bar(Xd, 'stacked');
set(gca, 'XTickLabel', names);
grid on;
ylabel('X_d [kW]');
legend({'Evaporator','Turbine','Condenser','Pump'}, 'Location','eastoutside');
ylim([0 17]);
title('Exergy destruction by component');

print('-dpng', '-r300', 'exergy_breakdown.png');

B = R{1};
fl = fluids{1};

Tc = refpropm('T','C',0,'',0,fl);  

Td = linspace(250, Tc-0.05, 300);
sL = zeros(size(Td));
sV = sL;

for i = 1:numel(Td)
    sL(i) = refpropm('S','T',Td(i),'Q',0,fl)/1e3;
    sV(i) = refpropm('S','T',Td(i),'Q',1,fl)/1e3;
end


sc = refpropm('S','C',0,'',0,fl)/1e3;  
Td = [Td Tc];
sL = [sL sc];
sV = [sV sc];

n = 150;

hh = linspace(B.h2, B.h3, n);
T23 = zeros(1,n);
s23 = T23;

for i = 1:n
    T23(i) = refpropm('T','P',B.Ph,'H',hh(i)*1e3,fl);
    s23(i) = refpropm('S','P',B.Ph,'H',hh(i)*1e3,fl)/1e3;
end

hh = linspace(B.h4, B.h1, n);
T41 = zeros(1,n);
s41 = T41;

for i = 1:n
    T41(i) = refpropm('T','P',B.Pl,'H',hh(i)*1e3,fl);
    s41(i) = refpropm('S','P',B.Pl,'H',hh(i)*1e3,fl)/1e3;
end

figure('Color','w');
hold on;
grid on;
box on;

plot(sL, Td-273.15, 'k-',  'LineWidth',1.5);   
plot(sV, Td-273.15, 'k--', 'LineWidth',1.5);   
plot(s23, T23-273.15, 'b', 'LineWidth',2);     
plot(s41, T41-273.15, 'c', 'LineWidth',2);                     

plot([B.s3 B.s3], [B.T3 B.T4s]-273.15, ...
    'g--', 'LineWidth',1.8);                                  

plot([B.s3 B.s4], [B.T3 B.T4]-273.15, ...
    'r-', 'LineWidth',2);                                     

plot([B.s1 B.s2], [B.T1 B.T2]-273.15, ...
    'b', 'LineWidth',2);                                      

P = [B.s1 B.T1;
     B.s2 B.T2;
     B.s3 B.T3;
     B.s4 B.T4;
     B.s3 B.T4s];

plot(P(:,1), P(:,2)-273.15, 'ko', ...
    'MarkerFaceColor','y', 'MarkerSize',8);

lab = {'1','2','3','4','4s'};
off = [-0.04 -3;
        0.03  3;
        0.03  2;
        0.03  0;
       -0.07 -2];

for i = 1:5
    text(P(i,1)+off(i,1), P(i,2)-273.15+off(i,2), lab{i}, ...
        'FontSize',13, 'FontWeight','bold');
end

xlabel('s  [kJ/(kg K)]');
ylabel('T  [^\circC]');
title('T-s diagram of the ORC (R245fa)');

legend({'Sat. liquid','Sat. vapor', ...
        'Isobaric heating 2-3','Isobaric cooling 4-1', ...
        'Isentropic 3-4s','Actual expansion 3-4'}, ...
        'Location','best');

print('-dpng', '-r300', 'Ts_R245fa.png');


lbl = {'mdot [kg/s]','h2 [kJ/kg]','T4s [C]','h4s [kJ/kg]', ...
       'h4 [kJ/kg]','s4 [kJ/kgK]','eta_t [-]','Wt [kW]', ...
       'Wp [kW]','Wnet [kW]','Qout [kW]','eta_th [%]', ...
       'Xd_pump [kW]','Xd_evap [kW]','Xd_turb [kW]','Xd_cond [kW]'};

man = [0.439913525 246.247597 53.47783 448.292488 453.345128 1.82803058 ...
       0.80007371 8.894995 0.193825 8.701171 91.298829 8.701171 0 ...
       10.123589 2.013385 3.325661];

sw = [B.mdot B.h2 B.T4s-273.15 B.h4s B.h4 B.s4 B.etaT ...
      B.Wt B.Wp B.Wnet B.Qout B.eta_th*100 ...
      B.Xd_p B.Xd_ev B.Xd_t B.Xd_c];

fprintf('\n%-16s %12s %12s %10s\n', ...
    'Quantity','Manual','REFPROP','diff[%]');

for i = 1:numel(man)
    if man(i) ~= 0
        d = (sw(i)-man(i))/man(i)*100;
    else
        d = NaN;
    end

    fprintf('%-16s %12.4f %12.4f %10.3f\n', ...
        lbl{i}, man(i), sw(i), d);
end

fprintf('\n%-10s %8s %9s %9s %8s %8s %8s %8s %8s %9s\n', ...
    'Fluid','mdot','Ph[kPa]','Pl[kPa]','T4[C]', ...
    'Wnet','Qout','eta_th%','eta_II%','Xd_tot');

for k = 1:4
    r = R{k};

    fprintf('%-10s %8.4f %9.1f %9.1f %8.2f %8.3f %8.2f %8.3f %8.2f %9.3f\n', ...
        names{k}, r.mdot, r.Ph, r.Pl, r.T4-273.15, ...
        r.Wnet, r.Qout, r.eta_th*100, r.eta_II*100, r.Xd_tot);
end

figure('Color','w');

metrics = {'Wnet','eta_th','eta_II','Xd_tot'};
ylab = {'W_{net} [kW]','\eta_{th} [-]', ...
        '\eta_{II} [-]','\SigmaX_d [kW]'};

for m = 1:4
    subplot(2,2,m);
    bar(cellfun(@(r) r.(metrics{m}), R));
    set(gca,'XTickLabel',names);
    xtickangle(30);
    ylabel(ylab{m});
    grid on;
end

print('-dpng', '-r300', 'fluid_comparison.png');


function R = orc_cycle(fluid, par, etaT)

    k = 1e3;

    T1  = par.T1C + 273.15;
    Tev = par.TevC + 273.15;
    T3  = Tev + par.dTsh;

    Pl = refpropm('P','T',T1,'Q',0,fluid);
    Ph = refpropm('P','T',Tev,'Q',1,fluid);

    h1 = refpropm('H','T',T1,'Q',0,fluid)/k;
    s1 = refpropm('S','T',T1,'Q',0,fluid)/k;

    h2 = refpropm('H','P',Ph,'S',s1*k,fluid)/k;
    T2 = refpropm('T','P',Ph,'S',s1*k,fluid);
    s2 = refpropm('S','P',Ph,'H',h2*k,fluid)/k;

    h3 = refpropm('H','T',T3,'P',Ph,fluid)/k;
    s3 = refpropm('S','T',T3,'P',Ph,fluid)/k;

    h4s = refpropm('H','P',Pl,'S',s3*k,fluid)/k;
    T4s = refpropm('T','P',Pl,'S',s3*k,fluid);

    if isempty(etaT)
        h4 = refpropm('H','T',par.T4C_base+273.15,'P',Pl,fluid)/k;
        etaT = (h3-h4)/(h3-h4s);
    else
        h4 = h3 - etaT*(h3-h4s);
    end

    T4 = refpropm('T','P',Pl,'H',h4*k,fluid);
    s4 = refpropm('S','P',Pl,'H',h4*k,fluid)/k;

    q4 = refpropm('Q','P',Pl,'H',h4*k,fluid);

    v3 = 1/refpropm('D','T',T3,'P',Ph,fluid);
    v4 = 1/refpropm('D','P',Pl,'H',h4*k,fluid);

    mdot = par.Qin/(h3-h2);

    Wt   = mdot*(h3-h4);
    Wp   = mdot*(h2-h1);
    Wnet = Wt-Wp;

    Qout   = mdot*(h4-h1);
    eta_th = Wnet/par.Qin;

    T0 = par.T0;
    TH = par.TH;
    TL = par.TL;

    Xd_p  = T0*mdot*(s2-s1);
    Xd_ev = T0*(mdot*(s3-s2) - par.Qin/TH);
    Xd_t  = T0*mdot*(s4-s3);
    Xd_c  = T0*(mdot*(s1-s4) + Qout/TL);

    Xin   = par.Qin*(1-T0/TH);
    Xd_tot = Xd_p+Xd_ev+Xd_t+Xd_c;

    eta_II = Wnet/Xin;

    bal = Xin - Wnet - Xd_tot - Qout*(1-T0/TL);  

    R = struct('fluid',fluid, ...
        'T1',T1,'T2',T2,'T3',T3,'T4',T4,'T4s',T4s, ...
        'Pl',Pl,'Ph',Ph, ...
        'h1',h1,'h2',h2,'h3',h3,'h4',h4,'h4s',h4s, ...
        's1',s1,'s2',s2,'s3',s3,'s4',s4, ...
        'q4',q4,'v3',v3,'v4',v4,'etaT',etaT, ...
        'mdot',mdot,'Wt',Wt,'Wp',Wp,'Wnet',Wnet, ...
        'Qout',Qout,'eta_th',eta_th, ...
        'Xd_p',Xd_p,'Xd_ev',Xd_ev,'Xd_t',Xd_t,'Xd_c',Xd_c, ...
        'Xd_tot',Xd_tot,'Xin',Xin,'eta_II',eta_II,'bal',bal);

end

function print_cycle(R, name)

    fprintf('\n================ %s ================\n', name);
    fprintf('P_low = %.2f kPa, P_high = %.2f kPa\n', R.Pl, R.Ph);
    fprintf('State   T[C]     h[kJ/kg]   s[kJ/kgK]\n');

    fprintf('  1   %7.2f  %10.3f  %9.5f\n', ...
        R.T1-273.15, R.h1, R.s1);

    fprintf('  2   %7.2f  %10.3f  %9.5f\n', ...
        R.T2-273.15, R.h2, R.s2);

    fprintf('  3   %7.2f  %10.3f  %9.5f\n', ...
        R.T3-273.15, R.h3, R.s3);

    fprintf(' 4s   %7.2f  %10.3f  %9.5f\n', ...
        R.T4s-273.15, R.h4s, R.s3);

    fprintf('  4   %7.2f  %10.3f  %9.5f   (Q4 = %.3f)\n', ...
        R.T4-273.15, R.h4, R.s4, R.q4);

    fprintf('mdot = %.4f kg/s | eta_t = %.4f | v4/v3 = %.2f\n', ...
        R.mdot, R.etaT, R.v4/R.v3);

    fprintf('Wt = %.3f kW | Wp = %.3f kW | Wnet = %.3f kW | Qout = %.3f kW\n', ...
        R.Wt, R.Wp, R.Wnet, R.Qout);

    fprintf('eta_th = %.3f %% | eta_II = %.3f %%\n', ...
        R.eta_th*100, R.eta_II*100);

    fprintf(['Xd: pump %.4f | evap %.3f | turb %.3f | cond %.3f | ' ...
             'total %.3f kW (balance err %.1e)\n'], ...
        R.Xd_p, R.Xd_ev, R.Xd_t, R.Xd_c, R.Xd_tot, R.bal);

end