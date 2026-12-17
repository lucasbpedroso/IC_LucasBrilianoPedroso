

m=1;
b=.4;
k=2;

% % figure
% % hold on
% % for m = 0.1:.2:2
% % G = tf(1/m, [1 b/m k/m])
% % 
% % %step(G)
% % 
% % bode(G)
% % 
% % end


G = tf(1/m, [1 b/m k/m])


figure
%sigma(G,'b')
grid
hold on
  for m=.1:.2:2
        
      
      Gr=tf(1/m, [1 b/m k/m]);
       
        
       
        
        %sigma(Gr,'r')
      
        sysE = (Gr - G)*inv(G);
        
        %sigma(sysE,'c')
        
       sigma(inv(sysE),'g')

%pause
    end;
    w=logspace(-2,3,100);
    semilogx(w,20*log10(inverro),'m');
