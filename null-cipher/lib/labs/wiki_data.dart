import '../core/i18n/bi.dart';

enum WikiCategory { attack, defense, concept }

class WikiEntry {
  const WikiEntry(
    this.id,
    this.name,
    this.category,
    this.summary,
    this.how,
    this.defense,
  );

  final String id;
  final Bi name;
  final WikiCategory category;
  final Bi summary;
  final Bi how;
  final Bi defense;
}

const owaspTop10 = <String>[
  'A01 Broken Access Control',
  'A02 Cryptographic Failures',
  'A03 Injection',
  'A04 Insecure Design',
  'A05 Security Misconfiguration',
  'A06 Vulnerable and Outdated Components',
  'A07 Identification and Authentication Failures',
  'A08 Software and Data Integrity Failures',
  'A09 Security Logging and Monitoring Failures',
  'A10 Server-Side Request Forgery',
];

const wikiEntries = <WikiEntry>[
  WikiEntry(
    'phishing',
    Bi('Phishing', 'Phishing'),
    WikiCategory.attack,
    Bi(
      'Mensagem falsa que imita uma empresa ou pessoa para roubar credenciais ou induzir um clique perigoso.',
      'Fake message imitating a company or person to steal credentials or trick you into a risky click.',
    ),
    Bi(
      'Links e anexos disfarçados, páginas de login clonadas e senso de urgência, como "sua conta será bloqueada".',
      'Disguised links and attachments, cloned login pages and a sense of urgency, like "your account will be locked".',
    ),
    Bi(
      'Confira o domínio real, desconfie de urgência, use MFA e um gerenciador de senhas (ele não preenche em domínio falso).',
      'Check the real domain, distrust urgency, use MFA and a password manager (it will not autofill on a fake domain).',
    ),
  ),
  WikiEntry(
    'sqli',
    Bi('SQL Injection', 'SQL Injection'),
    WikiCategory.attack,
    Bi(
      'Dados do usuário se misturam ao comando SQL e o banco executa algo que o desenvolvedor não previu.',
      'User data gets mixed into the SQL command and the database runs something the developer did not intend.',
    ),
    Bi(
      'Acontece quando a aplicação monta consultas concatenando texto vindo de formulários, URLs ou cabeçalhos.',
      'Happens when the application builds queries by concatenating text from forms, URLs or headers.',
    ),
    Bi(
      'Use consultas parametrizadas (prepared statements) ou ORM, valide entradas, dê ao app um usuário de banco com privilégio mínimo e trate WAF como camada extra.',
      'Use parameterized queries (prepared statements) or an ORM, validate input, give the app a least-privilege database user and treat a WAF as an extra layer.',
    ),
  ),
  WikiEntry(
    'xss',
    Bi('XSS (Cross-Site Scripting)', 'XSS (Cross-Site Scripting)'),
    WikiCategory.attack,
    Bi(
      'O site exibe conteúdo não tratado e o navegador da vítima executa um script que não deveria.',
      'The site renders untreated content and the victim browser runs a script it should not.',
    ),
    Bi(
      'O script roda com os privilégios da página: pode ler dados na tela, agir em nome do usuário ou tentar roubar sessão.',
      'The script runs with the page privileges: it can read on-screen data, act as the user or try to steal a session.',
    ),
    Bi(
      'Escape a saída conforme o contexto (HTML, atributo, JS), adote Content-Security-Policy, cookies HttpOnly e sanitize HTML rico.',
      'Escape output for its context (HTML, attribute, JS), adopt Content-Security-Policy, HttpOnly cookies and sanitize rich HTML.',
    ),
  ),
  WikiEntry(
    'csrf',
    Bi('CSRF', 'CSRF'),
    WikiCategory.attack,
    Bi(
      'Faz o navegador de uma vítima já logada enviar uma ação que ela não pretendia fazer.',
      'Makes the browser of an already logged-in victim send an action they did not intend.',
    ),
    Bi(
      'Como o navegador anexa cookies automaticamente, um site malicioso pode disparar requisições para o site legítimo.',
      'Since the browser attaches cookies automatically, a malicious site can trigger requests to the legitimate one.',
    ),
    Bi(
      'Tokens anti-CSRF, cookies SameSite, verificação de origem e reautenticação em ações sensíveis.',
      'Anti-CSRF tokens, SameSite cookies, origin checks and re-authentication for sensitive actions.',
    ),
  ),
  WikiEntry(
    'mitm',
    Bi('Man-in-the-Middle', 'Man-in-the-Middle'),
    WikiCategory.attack,
    Bi(
      'Um intruso se coloca entre duas partes para espionar ou alterar a comunicação.',
      'An intruder sits between two parties to eavesdrop on or alter the communication.',
    ),
    Bi(
      'Comum em Wi-Fi aberto e redes comprometidas, quando o tráfego não é cifrado ou o certificado não é validado.',
      'Common on open Wi-Fi and compromised networks, when traffic is not encrypted or the certificate is not validated.',
    ),
    Bi(
      'HTTPS/TLS com validação de certificado, HSTS, VPN em redes não confiáveis e atenção a avisos de certificado.',
      'HTTPS/TLS with certificate validation, HSTS, VPN on untrusted networks and attention to certificate warnings.',
    ),
  ),
  WikiEntry(
    'ransomware',
    Bi('Ransomware', 'Ransomware'),
    WikiCategory.attack,
    Bi(
      'Malware que cifra arquivos e exige pagamento para devolver o acesso.',
      'Malware that encrypts files and demands payment to restore access.',
    ),
    Bi(
      'Costuma entrar por phishing, RDP exposto ou falhas sem correção, e depois se espalha pela rede.',
      'Usually enters through phishing, exposed RDP or unpatched flaws, then spreads across the network.',
    ),
    Bi(
      'Backups offline e testados (regra 3-2-1), atualizações em dia, segmentação de rede, EDR e treinamento de usuários.',
      'Offline, tested backups (3-2-1 rule), up-to-date patches, network segmentation, EDR and user training.',
    ),
  ),
  WikiEntry(
    'ddos',
    Bi('DDoS', 'DDoS'),
    WikiCategory.attack,
    Bi(
      'Sobrecarga de um serviço com tráfego vindo de muitas origens até ele ficar indisponível.',
      'Overloading a service with traffic from many sources until it becomes unavailable.',
    ),
    Bi(
      'Usa redes de dispositivos infectados (botnets) ou amplificação por serviços abertos, como DNS e NTP.',
      'Uses networks of infected devices (botnets) or amplification through open services, like DNS and NTP.',
    ),
    Bi(
      'CDN e proteção anti-DDoS, rate limiting, autoscaling e um plano de resposta ensaiado.',
      'CDN and anti-DDoS protection, rate limiting, autoscaling and a rehearsed response plan.',
    ),
  ),
  WikiEntry(
    'bruteforce',
    Bi(
      'Força bruta e credential stuffing',
      'Brute force and credential stuffing',
    ),
    WikiCategory.attack,
    Bi(
      'Tentar muitas senhas até acertar, ou reaproveitar logins vazados em outros sites.',
      'Trying many passwords until one works, or reusing logins leaked from other sites.',
    ),
    Bi(
      'Automação testa milhões de combinações; quem reutiliza a mesma senha em vários sites fica exposto a vazamentos alheios.',
      'Automation tests millions of combinations; anyone reusing the same password across sites is exposed to others leaks.',
    ),
    Bi(
      'Senhas longas e únicas, MFA, limite e bloqueio de tentativas, e armazenar senhas com hash lento e salt (argon2id, bcrypt).',
      'Long unique passwords, MFA, attempt limits and lockouts, and storing passwords with slow salted hashes (argon2id, bcrypt).',
    ),
  ),
  WikiEntry(
    'social',
    Bi('Engenharia social', 'Social engineering'),
    WikiCategory.attack,
    Bi(
      'Manipulação de pessoas, e não de sistemas, para obter acesso ou informação.',
      'Manipulating people, not systems, to gain access or information.',
    ),
    Bi(
      'Pretexting (história falsa), vishing (telefone), isca com pendrives ou se passar pelo suporte.',
      'Pretexting (fake story), vishing (phone), bait with USB sticks or posing as support.',
    ),
    Bi(
      'Confirmar identidade por outro canal, processos claros para pedidos sensíveis e uma cultura em que perguntar é normal.',
      'Verify identity through another channel, clear processes for sensitive requests and a culture where asking is normal.',
    ),
  ),
  WikiEntry(
    'zeroday',
    Bi('Zero-day', 'Zero-day'),
    WikiCategory.attack,
    Bi(
      'Falha desconhecida pelo fornecedor, explorada antes de existir correção.',
      'A flaw unknown to the vendor, exploited before a fix exists.',
    ),
    Bi(
      'Por não haver patch, depende de camadas de defesa e de detectar comportamento anormal.',
      'Since there is no patch, it relies on layered defense and detecting abnormal behavior.',
    ),
    Bi(
      'Defesa em profundidade, atualização rápida assim que o patch sai, monitoramento, menor privilégio e segmentação.',
      'Defense in depth, fast patching once the fix ships, monitoring, least privilege and segmentation.',
    ),
  ),
  WikiEntry(
    'mfa',
    Bi('MFA / 2FA', 'MFA / 2FA'),
    WikiCategory.defense,
    Bi(
      'Autenticação com mais de um fator: algo que você sabe, tem ou é.',
      'Authentication with more than one factor: something you know, have or are.',
    ),
    Bi(
      'Mesmo que a senha vaze, o atacante ainda precisa do segundo fator (app, chave física ou biometria).',
      'Even if the password leaks, the attacker still needs the second factor (app, hardware key or biometrics).',
    ),
    Bi(
      'Prefira chaves FIDO2/passkeys ou apps TOTP a SMS, que pode ser desviado por SIM swap.',
      'Prefer FIDO2/passkeys or TOTP apps over SMS, which can be hijacked by SIM swap.',
    ),
  ),
  WikiEntry(
    'hashsalt',
    Bi('Hash com salt', 'Salted hashing'),
    WikiCategory.defense,
    Bi(
      'Forma correta de guardar senhas: nunca o texto, e sim um hash lento com um valor aleatório (salt) por usuário.',
      'The right way to store passwords: never the text, but a slow hash with a random per-user value (salt).',
    ),
    Bi(
      'O salt impede tabelas pré-calculadas (rainbow tables) e faz senhas iguais gerarem hashes diferentes.',
      'The salt defeats precomputed tables (rainbow tables) and makes equal passwords produce different hashes.',
    ),
    Bi(
      'Use argon2id, bcrypt ou scrypt. MD5 e SHA-1 puros são rápidos demais e não servem para senhas.',
      'Use argon2id, bcrypt or scrypt. Plain MD5 and SHA-1 are too fast and unfit for passwords.',
    ),
  ),
  WikiEntry(
    'firewall',
    Bi('Firewall', 'Firewall'),
    WikiCategory.defense,
    Bi(
      'Filtra o tráfego de rede segundo regras de origem, destino, porta e protocolo.',
      'Filters network traffic by rules on source, destination, port and protocol.',
    ),
    Bi(
      'Pode ser de borda, de host ou de aplicação web (WAF), e inspecionar de pacotes simples até o conteúdo.',
      'Can be perimeter, host-based or web application (WAF), inspecting anything from simple packets to content.',
    ),
    Bi(
      'Adote "negar por padrão": libere só o necessário e revise regras antigas periodicamente.',
      'Adopt "deny by default": allow only what is needed and review old rules periodically.',
    ),
  ),
  WikiEntry(
    'vpn',
    Bi('VPN', 'VPN'),
    WikiCategory.defense,
    Bi(
      'Túnel cifrado entre seu dispositivo e uma rede ou servidor remoto.',
      'Encrypted tunnel between your device and a remote network or server.',
    ),
    Bi(
      'Protege o tráfego em redes não confiáveis e permite acessar recursos internos sem expô-los à internet.',
      'Protects traffic on untrusted networks and lets you reach internal resources without exposing them to the internet.',
    ),
    Bi(
      'Não torna você anônimo nem substitui HTTPS: apenas move a confiança para o provedor da VPN.',
      'It does not make you anonymous nor replace HTTPS: it just moves trust to the VPN provider.',
    ),
  ),
  WikiEntry(
    'leastprivilege',
    Bi('Princípio do menor privilégio', 'Principle of least privilege'),
    WikiCategory.concept,
    Bi(
      'Cada pessoa, processo ou serviço recebe só as permissões necessárias para sua tarefa.',
      'Each person, process or service gets only the permissions its task requires.',
    ),
    Bi(
      'Se uma conta é comprometida, o estrago fica limitado ao que ela podia fazer.',
      'If an account is compromised, the damage is limited to what it could do.',
    ),
    Bi(
      'Contas separadas para admin, permissões por função, acesso temporário e revisão periódica de acessos.',
      'Separate admin accounts, role-based permissions, temporary access and periodic access reviews.',
    ),
  ),
  WikiEntry(
    'symasym',
    Bi(
      'Criptografia simétrica x assimétrica',
      'Symmetric vs asymmetric encryption',
    ),
    WikiCategory.concept,
    Bi(
      'Simétrica usa a mesma chave para cifrar e decifrar (AES). Assimétrica usa um par de chaves, pública e privada (RSA, ECC).',
      'Symmetric uses the same key to encrypt and decrypt (AES). Asymmetric uses a public/private key pair (RSA, ECC).',
    ),
    Bi(
      'A simétrica é rápida, mas exige compartilhar a chave. A assimétrica resolve a troca de chaves, mas é mais lenta.',
      'Symmetric is fast but requires sharing the key. Asymmetric solves key exchange but is slower.',
    ),
    Bi(
      'O TLS combina as duas: a assimétrica combina uma chave de sessão e a simétrica cifra os dados.',
      'TLS combines both: asymmetric agrees on a session key and symmetric encrypts the data.',
    ),
  ),
  WikiEntry(
    'pentest',
    Bi('Pentest e ethical hacking', 'Pentest and ethical hacking'),
    WikiCategory.concept,
    Bi(
      'Teste de invasão autorizado, com escopo e contrato definidos, para achar falhas antes de um criminoso.',
      'Authorized intrusion testing, with defined scope and contract, to find flaws before a criminal does.',
    ),
    Bi(
      'Segue fases como reconhecimento, análise de vulnerabilidades, exploração controlada e relatório com correções.',
      'Follows phases such as reconnaissance, vulnerability analysis, controlled exploitation and a report with fixes.',
    ),
    Bi(
      'Sem autorização por escrito, testar sistemas de terceiros é crime. Pratique em laboratórios próprios ou plataformas feitas para isso.',
      'Without written authorization, testing third-party systems is a crime. Practice in your own labs or platforms built for it.',
    ),
  ),
];
