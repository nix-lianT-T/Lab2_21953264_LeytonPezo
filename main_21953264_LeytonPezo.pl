
:- module('main_21953264_LeytonPezo', [
    vincularAgentes/4,
]).
:- use_module('Codigo-Base_21953264_LeytonPezo').
:- use_module('herramienta_21953264_LeytonPezo').
:- use_module('plataforma_21953264_LeytonPezo').
:- use_module('agente_21953264_LeytonPezo').
:- use_module('tarea_21953264_LeytonPezo').


/* RF06 vincularAgentes */


/* funciones Auxiliares */

%Cabecera: buscarAgente(Agentes, Id, Agente)/3
%Descripcion: busca un agente por su id en una lista de agentes
%Dom: Agentes (lista de agente) X Id (int)
%Rec: Agente (agente)
%Estrategia: recursion natural, porque no lleva acumulador
buscarAgente([Agente | Resto], Id, Encontrado) :-
    get_id_agente(Agente, IdAgente),
    ( IdAgente =:= Id
    -> Encontrado = Agente
    ;  buscarAgente(Resto, Id, Encontrado)
    ).

%Cabecera: vinculoValido(Supervisor, Subordinado)/2
%Descripcion: verifica que el supervisor pueda supervisar al subordinado
%Dom: Supervisor (agente) X Subordinado (agente)
%Rec: booleano
%Estrategia: no aplica
vinculoValido(Supervisor, Subordinado) :-
    get_rol_agente(Supervisor, orquestador),
    \+ get_rol_agente(Subordinado, orquestador), % \+ = "no"
    get_supervisor_agente(Subordinado, []).

%Cabecera: agregarSubordinado(Supervisor, IdSubordinado, NuevoSupervisor)/3
%Descripcion: agrega el id del subordinado al final de la lista de subordinados
%Dom: Supervisor (agente) X IdSubordinado (int)
%Rec: NuevoSupervisor (agente)
%Estrategia: no aplica
agregarSubordinado(Supervisor, IdSubordinado, NuevoSupervisor) :-
    get_subordinados_agente(Supervisor, Subordinados),
    append(Subordinados, [IdSubordinado], NuevosSubordinados),
    set_subordinados_agente(Supervisor, NuevosSubordinados, NuevoSupervisor).

%Cabecera: reemplazarAgente(Agentes, Nuevo, AgentesNuevos)/3
%Descripcion: cambia el agente que tiene el mismo id que Nuevo
%Dom: Agentes (lista de agente) X Nuevo (agente)
%Rec: AgentesNuevos (lista de agente)
%Estrategia: recursion natural, porque el resultado se arma con lo que liga la llamada recursiva
reemplazarAgente([], _, []).
reemplazarAgente([Agente | Resto], Nuevo, [Salida | RestoNuevo]) :-
    get_id_agente(Agente, Id),
    get_id_agente(Nuevo, IdNuevo),
    ( Id =:= IdNuevo -> Salida = Nuevo ; Salida = Agente ),
    reemplazarAgente(Resto, Nuevo, RestoNuevo).

%Cabecera: armarEvento(Plataforma, Supervisor, Subordinado, Evento)/4
%Descripcion: arma el string "ciclo N: A supervisa a B"
%Dom: Plataforma (plataforma) X Supervisor (agente) X Subordinado (agente)
%Rec: Evento (string)
%Estrategia: no aplica
armarEvento(Plataforma, Supervisor, Subordinado, Evento) :-
    get_ciclo_plataforma(Plataforma, Ciclo),
    get_nombre_agente(Supervisor, NombreSup),
    get_nombre_agente(Subordinado, NombreSub),
    format(string(Evento), "ciclo ~w: ~w supervisa a ~w", [Ciclo, NombreSup, NombreSub]).

%Cabecera: vincularAgentes(Plataforma, IdSupervisor, IdSubordinado, PlataformaSalida)/4
%Descripcion: el supervisor pasa a supervisar al subordinado
%Dom: Plataforma (plataforma) X IdSupervisor (int) X IdSubordinado (int)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
vincularAgentes(Plataforma, IdSupervisor, IdSubordinado, PlataformaSalida) :-
    get_agentes_plataforma(Plataforma, Agentes),
    buscarAgente(Agentes, IdSupervisor, Supervisor), % si no existe, falla
    buscarAgente(Agentes, IdSubordinado, Subordinado),
    vinculoValido(Supervisor, Subordinado),
    agregarSubordinado(Supervisor, IdSubordinado, NuevoSupervisor),
    set_supervisor_agente(Subordinado, IdSupervisor, NuevoSubordinado),
    reemplazarAgente(Agentes, NuevoSupervisor, Agentes1),
    reemplazarAgente(Agentes1, NuevoSubordinado, Agentes2),
    set_agentes_plataforma(Plataforma, Agentes2, Plataforma1),
    armarEvento(Plataforma, Supervisor, Subordinado, Evento),
    agregarHistorial(Plataforma1, Evento, PlataformaSalida).