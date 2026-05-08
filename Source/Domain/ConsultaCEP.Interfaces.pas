unit ConsultaCEP.Interfaces;

interface

uses
  ConsultaCEP.DTO;

type
  IGatewayEndereco = interface
    ['{16AA9E5F-1F60-4F19-95C7-1117135067B5}']
    function BuscarEndereco(const ACEP: string): TDadosEnderecoDTO;
    function Nome: string;
  end;

  IRepositorioConsulta = interface
    ['{F6D0A41D-5308-4DC8-A5B6-62523D971066}']
    function Salvar(const AConsulta: TConsultaCEPRecord): Int64;
    function ListarTodos: TArray<TConsultaCEPRecord>;
  end;

  IConsultaCEPService = interface
    ['{22D423D6-C51F-4F94-924B-33C84C68206B}']
    function ConsultarCEP(const ACEP: string): TDadosEnderecoDTO;
    function ObterHistorico: TArray<TConsultaCEPRecord>;
  end;

implementation

end.
