%% MAIN T2 - approfondimento thon tematica voce %ps ctrl R /T commenti , i valori nelle celle si trovano x{i}(n)
% Valutazione campionaria dei parametri acustici estraibili da dataset
% VOICED
% Traccia: 
% A- Produrre una valutazione campionaria di differenze sui parametri estratti attraverso 
% due o più sw di analisi della voce (es. Praat vs. BioVoice).
%su excel
%%
% B- Produrre una valutazione campionaria dell'analisi spettrale (PSD,
% Welch) su una serie di segnali identificando i picchi in frequenza di
% tali spettri - eventualmente confrontarli con i valori estratti tramite
% sw dedicati. 
clc;clear;close all;
% Utilizzo della funzione
cartella = 'C:\Users\pietr\Desktop\elaborazione segnali biomedici\tesina_easy\Biovoice_analized\audio\segnale+info,txt';
struttura = creaStrutturaCompleta(cartella);
%INIZIALIZZAZIONIE MATRICI
pxx_dB=cell(length(struttura),1);
matrice_formanti=zeros(length(struttura),4);
wt=cell(length(struttura),1);
f_w=cell(length(struttura),1);
matrice_med_biovoice_prat=[173.989	900.141	1290.6715	2665.472;
183.120	840.025	1245.6205	3147.8365;
171.226	768.9245	1356.2875	2830.969;
250.088	837.7635	1288.9295	3379.9145;
164.2915	707.57	1345.997	2729.761;
152.3145	787.4015	1392.805	3217.601;
149.044	678.8655	1574.4265	2899.9455;
146.766	870.997	1632.6505	2808.33
]; %matrice intorno alla quale si cercano le formanti nel vettore i esimo
% for i = 1:length(struttura)
%     fprintf('=== %s ===\n', struttura(i).nomeFile);
%     fprintf('Dimensione segnale: %s\n', mat2str(size(struttura(i).segnale)));
%     fprintf('Primi 5 valori segnale: %s\n', mat2str(struttura(i).segnale(1:min(5,end))));
%     fprintf('Info (prime 50 caratteri): %s\n', struttura(i).info(1:min(50,end)));
%     fprintf('\n');
% end
%PARAMETRI WELCH
for i= 1:length(struttura)
x_signal=struttura(i).segnale;
N = 1024;   % dimensione finestra
wind = hann(N); %tipo di finestra(hamming)
nfft=2048; %punti usati per fare la FFT
overlap=512;%finestra di overlap
fs=8000; % da articolo

[pxx_welch,f] = pwelch(x_signal,wind,overlap,nfft,fs,'psd'); %calcolo della welch

pxx_dB{i}=10*log10(pxx_welch);
%cerco soglia rumore da articolo stanza con rumore < 30 dB
picco_massimo = max(pxx_dB{i});% trova picco massimo
indici_rumore = f > 3000 & f < 4000;% prendo parte spettro senza picchi (3500-4000 Hz)
pxx_rumore = pxx_dB{i}(indici_rumore);% vettore logico indici_rumore, 1 se è in f 0 se è fuori
soglia_rumore = median(pxx_rumore(i));  % Mediana per evitare peso dei picchi, soglia in dB sotto alla quale viene considerato rumore nella PSD

% fprintf('Picco massimo: %.1f dB\n', picco_massimo);
% fprintf('Livello rumore: %.1f dB\n', soglia_rumore);
[pks, locs] = findpeaks(pxx_dB{i}, 'MinPeakHeight', soglia_rumore, 'MinPeakDistance', 3); %pks(ampiezze) locs(indice posizione f)


%trovo i picchi
v_picchif=f(locs);%vettore dei valori in frequenza dei picchi
distanze =pdist2(matrice_med_biovoice_prat(i,:)',v_picchif); %confronta la distanza di ogni riga della riga (i) trasposta rispetto al vettore v_picchif
[~, idx] = min(distanze, [], 2);    %calcola la distanza minima in distanze
matrice_formanti(i,:)=v_picchif(idx)'; %un vettore riga indicizzato in un vettore colonna = vettore colonna per questo va trasposto


figure(1)
title("Periodogram Using Welch - modificando la finestra")
plot(f,pxx_dB{1})
xlabel('Frequency (Hz)')
ylabel('Magnitude (dB)')
axis tight


%%

%guarda wt,f_w sopra inizializzate come cell


% C - Sviluppo di codice che permetta di:
%     -una rappresentazione TF-CWT del segnale passato
%     -ricerca dei massimi locali dato range FX (da input valore centrale e di dispersione)
%     -plot dell'andamento di tali valori.

%x_signal_norm = x_signal / max(abs(x_signal));  % Normalizzazione segnale per migliore rapp -1 e 1
[wt{i},f_w{i}]=cwt(x_signal,fs,'VoicesPerOctave',40);% aumentanto le voci per ottava si migliora la risoluzione in f / wt>>>
%f_w --> sono in ordine decrescente, f_w(1)=max frequenza

end
% rappresentazione di un segnale in funzione di var(numero del segnale)
% PARAMETRI DA MODIFICARE!!!(var)
var=8;
wt_abs = abs(wt{var});% Ampiezza wavelett
wt_norm = wt_abs / max(wt_abs(:));  % Normalizza al picco
wt_dB = 20*log10(wt_norm + eps);    % dB per rappresentazione


% VISUALIZZAZIONE rappresentazione TF-CWT
t = (0:length(struttura(var).segnale)-1) / fs;     % Tempo in secondi

% VISUALIZZAZIONE rappresentazione TF-CWT
figure(2);
imagesc(t, f_w{var}, wt_dB);              % wt_dB è la matrice da visualizzare
axis xy;                                  % Orienta l'asse Y (frequenze in alto)
colormap('jet');                          % Mappa colori
colorbar;                                 % Barra dei colori

% ===== AGGIUNTE SOLO PER VISUALIZZAZIONE =====
clim([-60 0]);          % Mostra solo da -60 a 0 dB (i valori < -60 saranno blu scuro)
ylim([50 3500]);         % Mostra solo le frequenze vocali (50-3500 Hz)
set(gca, 'YScale', 'log'); % Scala log per vedere meglio le formanti

xlabel('Tempo (s)');
ylabel('Frequenza (Hz)');
title('Spettrogramma TF-CWT');
%%
% PICCHI CWT - MASSIMO PER OGNI COLONNA

freq_target = 730;
freq_spread = 150;
percentile_soglia = 10;

% frequenze estreme analizzate
freq_min = max(0.1, freq_target - freq_spread);
freq_max = min(3500, freq_target + freq_spread);

% Per vettore decrescente:
% - Le frequenze più alte sono all'inizio (indici piccoli)
% - Le frequenze più basse sono alla fine (indici grandi)
% Quindi: idx_min = indice della frequenza più ALTA nel range
%         idx_max = indice della frequenza più BASSA nel range

%trovo gli indici delle frequenze in f_w
idx_min = find(f_w{var} <= freq_max, 1, 'first');   
idx_max = find(f_w{var} >= freq_min, 1, 'last');    

%se esco dal vettore prendo l'indice estremo
if isempty(idx_min), idx_min = 1; end
if isempty(idx_max), idx_max = length(f_w{var}); end

% estraggo la sottomatrice che corrisponde in righe agli indici d'interesse
submatrix = wt_dB(idx_min:idx_max, :);

% Trovo il valore massimo di ogni colonna
[valmax_dB, righe_max] = max(submatrix, [], 1);

% Calcola soglia percentile
valori_validi = valmax_dB(isfinite(valmax_dB));%isfinite controlla che i valori siano validi restituisce ai validi il buleano 1 0 1
soglia_dB = prctile(valori_validi, percentile_soglia);%calcolo soglia percentile per rimuovere aoutliar

fprintf('Soglia (%d° percentile): %.2f dB\n', percentile_soglia, soglia_dB);

% 7. Applica soglia
keep = valmax_dB > soglia_dB;

colonne_picchi = find(keep);%trovo la posizione dei valori massimi
valori_picchi = valmax_dB(keep);%riscrivo il vettore dei massimi
righe_sottomatrice = righe_max(keep);% vedo in quale riga si trovavano

% 8. CONVERTI LE COORDINATE
% righe_locali è 1-based all'interno della sottomatrice
% riga_globale = riga_locale + idx_min - 1
righe_f_w = righe_sottomatrice + idx_min - 1;

% 9. Estrai frequenze e tempi dei punti da f_w e t
freq_picchi = f_w{var}(righe_f_w);
tempi_picchi = t(colonne_picchi);

% 10. FILTRA: rimuovi picchi fuori dal range di frequenze
mask_range = (freq_picchi >= freq_min) & (freq_picchi <= freq_max);%creo la maschera buleana
if ~all(mask_range) %controllo che i picchi siano dentro la wt_dB e riseleziono variabili nel range giusto per sicurezza(non necessario)
    fprintf('Rimossi %d picchi fuori range (%.0f-%.0f Hz)\n', ...
            sum(~mask_range), freq_min, freq_max);
    freq_picchi = freq_picchi(mask_range);
    tempi_picchi = tempi_picchi(mask_range);
    valori_picchi = valori_picchi(mask_range);
    colonne_picchi = colonne_picchi(mask_range);
end

% 12. PLOT
    figure(3);
    set(gcf, 'Position', [100, 100, 900, 500]); 
    plot(tempi_picchi, freq_picchi, 'b-', 'LineWidth', 2.5);
    hold on;
    yline(freq_target, 'r--', 'LineWidth', 2);
    yline(freq_min, 'g:', 'LineWidth', 1);
    yline(freq_max, 'g:', 'LineWidth', 1);
    
    xlabel('Tempo (s)', 'FontSize', 12);
    ylabel('Frequenza (Hz)', 'FontSize', 12);
    title(sprintf('Picchi CWT - Var %d (target: %d Hz)', var, freq_target), 'FontSize', 14);
    legend('Picchi', 'Target', 'Range min', 'Range max', 'Location', 'best');
    grid on;
    set(gca, 'YScale', 'log');
    
    xlim([min(tempi_picchi) - 0.1, max(tempi_picchi) + 0.5]);
    ylim([max(50, freq_min*0.5), min(3500, freq_max*2)]);
    
    % 13. STATISTICHE
    fprintf('\n STATISTICHE PICCHI:\n');
    fprintf('  Frequenza media: %.1f Hz\n', mean(freq_picchi));
    fprintf('  Deviazione std: %.1f Hz\n', std(freq_picchi));
    fprintf('  Frequenza min: %.1f Hz\n', min(freq_picchi));
    fprintf('  Frequenza max: %.1f Hz\n', max(freq_picchi));
    fprintf('  Ampiezza media: %.1f dB\n', mean(valori_picchi));

