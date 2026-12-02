:- module('plataforma_21953264_LeytonPezo',
    [
    plataforma/5,
    is_plataforma/1,
    get_agentes_plataforma/2,
    get_cola_plataforma/2,
    get_ciclo_plataforma/2,
    get_maxciclos_plataforma/2,
    get_seed_plataforma/2,
    get_historial_plataforma/2,
    set_agentes_plataforma/3,
    set_cola_plataforma/3,
    set_ciclo_plataforma/3,
    set_historial_plataforma/3,
    agregarHistorial/3
    ]).
:- use_module('Codigo-Base_21953264_LeytonPezo').
:- use_module('herramienta_21953264_LeytonPezo').
:- use_module('agente_21953264_LeytonPezo').
:- use_module('tarea_21953264_LeytonPezo').




/*TDA Plataforma*/
/*

Agentes(lista de agente) -> agentes
Cola(lista de tarea) -> tareas ordenadas por prioridad
Ciclo(int >= 0) -> ciclo actual, parte en 0
MaxCiclos(int > 0) -> maximo de ciclos
Seed(int > 0) -> semilla del generador de calidad
Historial(lista de string) -> eventos, del mas antiguo al mas reciente
*/



/* Constructor Plataforma */

%Cabecera: plataforma(Agentes, Tareas, MaxCiclos, Seed, Plataforma)/5
%Descripcion: base para crear un TDA plataforma
%Dom: Agentes (lista de agente) X Tareas (lista de tarea) X MaxCiclos (int) X Seed (int)
%Rec: Plataforma
%Estrategia: no aplica
plataforma(Agentes, Tareas, MaxCiclos, Seed,
           [Agentes, Cola, 0, MaxCiclos, Seed, []]) :-
    encolarTodas([], Tareas, Cola).

/* Auxiliares del constructor */

%Cabecera: encolarTodas(ColaAcum, Tareas, Cola)/3
%Descripcion: encola las tareas, en el orden de la lista
%Dom: ColaAcum (lista de tarea) X Tareas (lista de tarea)
%Rec: Cola (lista de tarea)
%Estrategia: recursion de cola
encolarTodas(Cola, [], Cola).
encolarTodas(ColaAcum, [Tarea | Resto], Cola) :-
    insertarEnCola(ColaAcum, Tarea, ColaNueva),
    encolarTodas(ColaNueva, Resto, Cola).

%Cabecera: insertarEnCola(Cola, Tarea, ColaNueva)/3
%Descripcion: pone la tarea en la cola, manteniendo el orden por prioridad
%Dom: Cola (lista de tarea) X Tarea (tarea)
%Rec: ColaNueva (lista de tarea)
%Estrategia: recursion natural
insertarEnCola([], Tarea, [Tarea]).
insertarEnCola([Primera | Resto], Tarea, ColaNueva) :-
    get_prioridad_tarea(Primera, PrioPrimera),
    get_prioridad_tarea(Tarea, PrioTarea),
    ( PrioPrimera =< PrioTarea
    -> ColaNueva = [Primera | Cola2],
       insertarEnCola(Resto, Tarea, Cola2)
    ;  ColaNueva = [Tarea, Primera | Resto]
    ).



/* Pertenencia */

%Cabecera: is_plataforma(Termino)/1
%Descripcion: verifica que un termino tiene la forma de una plataforma
%Dom: Termino (termino)
%Rec: booleano
%Estrategia: no aplica
is_plataforma([Agentes, Cola, Ciclo, MaxCiclos, Seed, Historial]) :-
    is_list(Agentes),
    forall(member(A, Agentes), is_agente(A)), % forall = "para todo", member = "miembro"
    is_list(Cola),
    forall(member(T, Cola), is_tarea(T)),
    integer(Ciclo), Ciclo >= 0,
    integer(MaxCiclos), MaxCiclos > 0,
    integer(Seed), Seed > 0,
    is_list(Historial),
    forall(member(E, Historial), string(E)).




/* Selectores */

%Cabecera: get_agentes_plataforma(Plataforma, Agentes)/2
%Descripcion: obtiene los agentes de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Agentes (lista de agente)
%Estrategia: no aplica
get_agentes_plataforma([Agentes, _, _, _, _, _], Agentes).

%Cabecera: get_cola_plataforma(Plataforma, Cola)/2
%Descripcion: obtiene la cola de tareas de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Cola (lista de tarea)
%Estrategia: no aplica
get_cola_plataforma([_, Cola, _, _, _, _], Cola).

%Cabecera: get_ciclo_plataforma(Plataforma, Ciclo)/2
%Descripcion: obtiene el ciclo actual de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Ciclo (int)
%Estrategia: no aplica
get_ciclo_plataforma([_, _, Ciclo, _, _, _], Ciclo).

%Cabecera: get_maxciclos_plataforma(Plataforma, MaxCiclos)/2
%Descripcion: obtiene el maximo de ciclos de una plataforma
%Dom: Plataforma (plataforma)
%Rec: MaxCiclos (int)
%Estrategia: no aplica
get_maxciclos_plataforma([_, _, _, MaxCiclos, _, _], MaxCiclos).

%Cabecera: get_seed_plataforma(Plataforma, Seed)/2
%Descripcion: obtiene la semilla de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Seed (int)
%Estrategia: no aplica
get_seed_plataforma([_, _, _, _, Seed, _], Seed).

%Cabecera: get_historial_plataforma(Plataforma, Historial)/2
%Descripcion: obtiene el historial de una plataforma
%Dom: Plataforma (plataforma)
%Rec: Historial (lista de string)
%Estrategia: no aplica
get_historial_plataforma([_, _, _, _, _, Historial], Historial).



/* Modificadores */

%Cabecera: set_agentes_plataforma(Plataforma, NuevosAgentes, PlataformaNueva)/3
%Descripcion: Modifica la lista de agentes de una plataforma, devolviendo una copia
%Dom: Plataforma (plataforma) X NuevosAgentes (lista de agente)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_agentes_plataforma([_, C, Ci, M, S, H], NuevosAgentes,
                       [NuevosAgentes, C, Ci, M, S, H]).

%Cabecera: set_cola_plataforma(Plataforma, NuevaCola, PlataformaNueva)/3
%Descripcion: Modifica la cola de tareas de una plataforma, devolviendo una copia
%Dom: Plataforma (plataforma) X NuevaCola (lista de tarea)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_cola_plataforma([A, _, Ci, M, S, H], NuevaCola,
                    [A, NuevaCola, Ci, M, S, H]).

%Cabecera: set_ciclo_plataforma(Plataforma, NuevoCiclo, PlataformaNueva)/3
%Descripcion: Modifica el ciclo actual de una plataforma, devolviendo una copia
%Dom: Plataforma (plataforma) X NuevoCiclo (int)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_ciclo_plataforma([A, C, _, M, S, H], NuevoCiclo,
                     [A, C, NuevoCiclo, M, S, H]).

%Cabecera: set_historial_plataforma(Plataforma, NuevoHistorial, PlataformaNueva)/3
%Descripcion: Modifica el historial de una plataforma, devolviendo una copia
%Dom: Plataforma (plataforma) X NuevoHistorial (lista de string)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
set_historial_plataforma([A, C, Ci, M, S, _], NuevoHistorial,
                         [A, C, Ci, M, S, NuevoHistorial]).



/* Auxiliar del historial */

%Cabecera: agregarHistorial(Plataforma, Evento, PlataformaNueva)/3
%Descripcion: agrega un evento al final del historial
%Dom: Plataforma (plataforma) X Evento (string)
%Rec: PlataformaNueva (plataforma)
%Estrategia: no aplica
agregarHistorial(Plataforma, Evento, PlataformaNueva) :-
    get_historial_plataforma(Plataforma, Historial),
    append(Historial, [Evento], NuevoHistorial),
    set_historial_plataforma(Plataforma, NuevoHistorial, PlataformaNueva).



/*FUNCIONES PRINCIPALES RF05 RF17*/


/* RF06 vincularAgentes */


/* funciones Auxiliares */

%Cabecera: buscarAgente(Agentes, Id, Agente)/3
%Descripcion: busca un agente por su id en una lista de agentes
%Dom: Agentes (lista de agente) X Id (int)
%Rec: Agente (agente)
%Estrategia: recursion natural.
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
%Estrategia: recursion natural.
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






/* RF07 encolarTarea */
/* funciones Auxiliares */



%Cabecera: buscarEnCola(Cola, IdTarea, Tarea)/3
%Descripcion: busca una tarea por su id en una lista de tareas
%Dom: Cola (lista de tarea) X IdTarea (int)
%Rec: Tarea (tarea)
%Estrategia: recursion natural.
buscarEnCola([Tarea | Resto], IdTarea, Encontrada) :-
    get_id_tarea(Tarea, Id),
    ( Id =:= IdTarea
    -> Encontrada = Tarea
    ;  buscarEnCola(Resto, IdTarea, Encontrada)
    ).

%Cabecera: buscarTarea(Plataforma, IdTarea, Tarea)/3
%Descripcion: busca una tarea por su id en la cola de la plataforma
%Dom: Plataforma (plataforma) X IdTarea (int)
%Rec: Tarea (tarea)
%Estrategia: no aplica
buscarTarea(Plataforma, IdTarea, Tarea) :-
    get_cola_plataforma(Plataforma, Cola),
    buscarEnCola(Cola, IdTarea, Tarea).

%Cabecera: noExisteId(Cola, Id)/2
%Descripcion: verifica que ninguna tarea de la cola tenga ese id
%Dom: Cola (lista de tarea) X Id (int)
%Rec: booleano
%Estrategia: recursion natural, porque no lleva acumulador
noExisteId([], _).
noExisteId([Tarea | Resto], Id) :-
    get_id_tarea(Tarea, IdTarea),
    IdTarea =\= Id,
    noExisteId(Resto, Id).

%Cabecera: encolarTarea(Plataforma, Tarea, PlataformaSalida)/3
%Descripcion: inserta la tarea en la cola segun su prioridad
%Dom: Plataforma (plataforma) X Tarea (tarea)
%Rec: PlataformaSalida (plataforma)
%Estrategia: no aplica
encolarTarea(Plataforma, Tarea, PlataformaSalida) :-
    get_id_tarea(Tarea, Id),
    get_cola_plataforma(Plataforma, Cola),
    noExisteId(Cola, Id),
    insertarEnCola(Cola, Tarea, ColaNueva),
    set_cola_plataforma(Plataforma, ColaNueva, PlataformaSalida).









/* RF08 agentesPorRol */

/* Funciones Auxiliares  */
%Cabecera: agenteDisponible(Agente)/1
%Descripcion: verifica que el agente este disponible y tenga tokens
%Dom: Agente (agente)
%Rec: booleano
%Estrategia: no aplica
agenteDisponible(Agente) :-
    get_tokens_agente(Agente, Tokens),
    Tokens > 0,
    get_estado_agente(Agente, disponible).


%Cabecera: delRol(Rol, Agente)/2
%Descripcion: verifica que el agente tenga ese rol
%Dom: Rol (atomo de roles) X Agente (agente)
%Rec: booleano
%Estrategia: no aplica
delRol(Rol, Agente) :-
    get_rol_agente(Agente, Rol).

%Cabecera: esGenerico(Agente)/1
%Descripcion: verifica que el agente sea generico
%Dom: Agente (agente)
%Rec: booleano
%Estrategia: no aplica
esGenerico(Agente) :-
    get_rol_agente(Agente, generico).

%Cabecera: agentesPorRol(Plataforma, Rol, Agentes)/3
%Descripcion: entrega los candidatos: primero los disponibles del rol y despues los genericos disponibles
%Dom: Plataforma (plataforma) X Rol (atomo de roles)
%Rec: Agentes (lista de agente)
%Estrategia: orden superior, porque cada grupo se selecciona con include
agentesPorRol(Plataforma, Rol, Agentes) :-
    get_agentes_plataforma(Plataforma, TodosLosAgentes),
    include(agenteDisponible, TodosLosAgentes, Disponibles), 
    include(delRol(Rol), Disponibles, DelRol),
    include(esGenerico, Disponibles, Genericos),
    ( Rol == generico
    -> Agentes = Genericos % si el rol es generico, el grupo se repetiria
    ;  append(DelRol, Genericos, Agentes)
    ).
