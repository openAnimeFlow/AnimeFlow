#include <winsock2.h>
#include <ws2tcpip.h>
#include <iphlpapi.h>

// Keep the variable-length MIB_IF_TABLE2 and its alignment in the Windows SDK.
using VisitInterface = void (*)(ULONG64 luid, ULONG64 received, ULONG64 sent);

extern "C" __declspec(dllexport) DWORD AnimeFlowVisitNetworkInterfaces(
    VisitInterface visit) {
  MIB_IF_TABLE2* table = nullptr;
  const DWORD status = GetIfTable2(&table);
  if (status != NO_ERROR) return status;

  for (ULONG i = 0; i < table->NumEntries; ++i) {
    const auto& row = table->Table[i];
    visit(row.InterfaceLuid.Value, row.InOctets, row.OutOctets);
  }
  FreeMibTable(table);
  return NO_ERROR;
}
