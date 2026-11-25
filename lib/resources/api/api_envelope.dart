enum ResultsStatus { OK, ERROR }

class ResultCounts(var int rows) {
  var errors = 0;
  var created = 0;
  var updated = 0;
  var deleted = 0;
}

class SlicingInterface {
  // Return Only - Total row available based on the query
  int totalRows = 0;

  // Start row to return, 1 based
  int? startRow;

  // End row to return, this is inclusive, ie, start/end of 1,3 will return row 1,2,3
  int? endRow;

  // Size of the slice to take - can be treated as 'page size' for paging, or slice size if total rows specified but no end row
  int? sliceSize;

  // Page to return, 1 based
  int? page;
}

/// API Envelope
///
/// This is a wrapper that all calls to the Splixer API use.  It wraps the actual
/// data and provides standardized information on slicing, counts, errors, etc.
class ApiEnvelope(final ResultsStatus status, final String version) {
  ResultCounts? counts;
  SlicingInterface? slicing;
  dynamic item;
  List<dynamic>? items;

  String? errorCode;
  String? errorMsg;
  String? extErrorMsg;

  /*
  List<String>? includes;
  int? perPage;   //legacy
  int? page;      //legacy
  */

  static ApiEnvelope fromJson(Map<String, Object?> json) {
    var status = json['status'] as String?;
    var version = json['version'] as String? ?? "1";
    var rs = ResultsStatus.OK;
    if (status != 'OK') {
      rs = ResultsStatus.ERROR;
    }
    var apiEnvelope = ApiEnvelope(rs, version);
    var rawData = json['data'];
    var rowCount = 0;
    if (rawData != null) {
      if (rawData is List) {
        apiEnvelope.items = rawData;
        rowCount = rawData.length;
      } else {
        apiEnvelope.item = rawData;
        rowCount = 1;
      }
    }
    if (json['counts'] != null) {
      var jsonCounts = json['counts'] as Map<String, Object?>;
      var rc = jsonCounts['rows'] as int? ?? rowCount;
      var res = ResultCounts(rc);
      res.errors = (jsonCounts['errors'] ?? 0) as int;
      res.created = (jsonCounts['created'] ?? 0) as int;
      res.updated = (jsonCounts['updated'] ?? 0) as int ;
      res.deleted = (jsonCounts['deleted'] ?? 0) as int ;
      apiEnvelope.counts = res;
    }
    apiEnvelope.errorCode = (json['errorCode'] ?? json['error_code']) as String?;

    return apiEnvelope;
  }

  Map<String, dynamic>? firstItem() {
    if (item != null) {
      return item as Map<String, dynamic>;
    } else if (items != null) {
      return items!.first() as Map<String, dynamic>;
    }
    return null;
  }
}
