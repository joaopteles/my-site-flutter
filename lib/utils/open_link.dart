import 'open_link_stub.dart'
    if (dart.library.html) 'open_link_web.dart'
    as impl;

/// Abre [url] numa nova aba na web.
///
/// Fora da web (app Android), retorna `false` e quem chamou mostra o
/// link para copiar — assim o projeto não precisa de dependências
/// externas como o `url_launcher`.
bool openLink(String url) => impl.openLink(url);
