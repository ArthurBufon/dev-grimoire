# Preferências por stack

## Preferências de Código

### Laravel

- Reserve o controller principal para o CRUD. Organize ações específicas em controllers por contexto. Quando várias ações mudam o mesmo status, agrupe-as no controller de status de cada interface e use um único Service para as transições permitidas e seus efeitos.
- Valide a entrada HTTP nos Form Requests. Os controllers delegam as regras de negócio aos Services e as consultas ficam em Queries. Nomeie o arquivo pelo tipo e a pasta pelo contexto, como `Pedido/Status/Service.php`.
- Na Query principal da entidade, use apenas os métodos de operação `index`, `show`, `store`, `update` e `destroy`. Um filtro da listagem pertence ao `index`. Uma consulta com outra finalidade, como contar pendências, fica em uma Query própria.
- Queries, Services de negócio e endpoints JSON retornam `{ sucesso, dados, erros }`. Respostas de página e redirecionamentos seguem o contrato da interface.
- Em migrations que transformam dados, preserve os demais campos e valide registros atuais e legados em uma base descartável. Se a transformação puder ser retomada ou repetida, confira também a segunda execução.

### React

- Antes de criar uma tela ou um componente, consulte o equivalente mais próximo no projeto. Mantenha as regras de negócio fora dos componentes e siga os padrões locais de estado e formulários.
- Concentre chamadas com `fetch` em `Queries/`, agrupadas por entidade e operação. Prepare `url` e `options` antes de chamar `fetch(url, options)` e devolva `{ sucesso, dados, erros }`. A tela apresenta o resultado.
