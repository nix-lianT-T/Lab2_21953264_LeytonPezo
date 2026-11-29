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