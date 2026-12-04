// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title RastreabilidadeExames
 * @notice Prova de conceito educacional de auditoria do fluxo laboratorial.
 * @dev Use apenas identificadores artificiais. Nunca grave dados pessoais ou clinicos.
 */
contract RastreabilidadeExames {
    address public administrador;
    mapping(address => bool) public operadores;

    enum Status {
        Solicitado,
        Coletado,
        RecebidoLaboratorio,
        EmProcessamento,
        Liberado
    }

    struct Exame {
        bool existe;
        Status status;
        uint256 criadoEm;
        uint256 atualizadoEm;
        address atualizadoPor;
    }

    mapping(uint256 => Exame) private exames;

    event OperadorAtualizado(address indexed operador, bool autorizado);
    event ExameCriado(uint256 indexed idExame, address indexed responsavel, uint256 dataHora);
    event StatusAtualizado(
        uint256 indexed idExame,
        Status statusAnterior,
        Status novoStatus,
        address indexed responsavel,
        uint256 dataHora
    );

    modifier somenteAdministrador() {
        require(msg.sender == administrador, "Somente administrador");
        _;
    }

    modifier somenteOperador() {
        require(operadores[msg.sender], "Operador nao autorizado");
        _;
    }

    constructor() {
        administrador = msg.sender;
        operadores[msg.sender] = true;
        emit OperadorAtualizado(msg.sender, true);
    }

    function definirOperador(address conta, bool autorizado) external somenteAdministrador {
        require(conta != address(0), "Endereco invalido");
        operadores[conta] = autorizado;
        emit OperadorAtualizado(conta, autorizado);
    }

    function criarExame(uint256 idExame) external somenteOperador {
        require(!exames[idExame].existe, "Exame ja cadastrado");

        exames[idExame] = Exame({
            existe: true,
            status: Status.Solicitado,
            criadoEm: block.timestamp,
            atualizadoEm: block.timestamp,
            atualizadoPor: msg.sender
        });

        emit ExameCriado(idExame, msg.sender, block.timestamp);
    }

    function avancarEtapa(uint256 idExame) external somenteOperador {
        Exame storage exame = exames[idExame];
        require(exame.existe, "Exame nao encontrado");
        require(exame.status != Status.Liberado, "Exame ja liberado");

        Status statusAnterior = exame.status;
        exame.status = Status(uint8(exame.status) + 1);
        exame.atualizadoEm = block.timestamp;
        exame.atualizadoPor = msg.sender;

        emit StatusAtualizado(
            idExame,
            statusAnterior,
            exame.status,
            msg.sender,
            block.timestamp
        );
    }

    function consultarExame(uint256 idExame)
        external
        view
        returns (
            Status status,
            uint256 criadoEm,
            uint256 atualizadoEm,
            address atualizadoPor
        )
    {
        Exame storage exame = exames[idExame];
        require(exame.existe, "Exame nao encontrado");
        return (exame.status, exame.criadoEm, exame.atualizadoEm, exame.atualizadoPor);
    }
}
