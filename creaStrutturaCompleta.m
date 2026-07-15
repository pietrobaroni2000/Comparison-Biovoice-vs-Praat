function struttura = creaStrutturaCompleta(cartellaPath)
% Crea una struttura con info dai file -info.txt e array segnali dai file .txt
% 
% Input:
%   cartellaPath (string): Percorso della cartella contenente i file
%
% Output:
%   struttura (struct array): Struttura con campi 'info' e 'segnale'

    % Trova tutti i file info.txt nella cartella
    fileList = dir(fullfile(cartellaPath, 'voice*-info.txt'));
    
    % Inizializza la struttura vuota
    struttura = struct('info', {}, 'segnale', {}, 'nomeFile', {});
    
    for i = 1:length(fileList)
        % Estrai il numero identificativo (es: 001 da voice001-info.txt)
        fileName = fileList(i).name;
        numero = extractBetween(fileName, 'voice', '-info.txt');
        numero = numero{1};
        
        % Percorsi dei file
        fileInfoPath = fullfile(cartellaPath, ['voice' numero '-info.txt']);
        fileSegnalePath = fullfile(cartellaPath, ['voice' numero '.txt']);
        
        % 1. LEGGI FILE INFO (prima colonna)
        try
            infoText = fileread(fileInfoPath);
        catch
            infoText = 'Errore nella lettura del file info';
            warning(['Errore nella lettura: ' fileInfoPath]);
        end
        
        % 2. LEGGI FILE SEGNALE E CONVERTI IN ARRAY (seconda colonna)
        try
            % Leggi il file di testo con i valori del segnale
            segnaleArray = load(fileSegnalePath);
            
            % Se è un vettore colonna, puoi trasporlo se preferisci riga
            % segnaleArray = segnaleArray'; % opzionale
            
        catch
            segnaleArray = [];
            warning(['Errore nella lettura del segnale: ' fileSegnalePath]);
        end
        
        % Aggiungi alla struttura
        struttura(i).info = infoText;
        struttura(i).segnale = segnaleArray;
        struttura(i).nomeFile = ['voice' numero];
        
    end
    
    fprintf('Struttura creata con successo! Trovati %d file.\n', length(struttura));
end
%%
%la frequenza di campionamento è sound(struttura(1).segnale, 8000); 8000Hz