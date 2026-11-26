import '/flutter_flow/flutter_flow_util.dart';
import '/index.dart';
import 'bible_home_widget.dart' show BibleHomeWidget;
import 'package:flutter/material.dart';

class BibleHomeModel extends FlutterFlowModel<BibleHomeWidget> {
  ///  State fields for stateful widgets in this page.

  // State field(s) for TextField_AIQuestion widget.
  FocusNode? textFieldAIQuestionFocusNode;
  TextEditingController? textFieldAIQuestionTextController;
  String? Function(BuildContext, String?)?
      textFieldAIQuestionTextControllerValidator;

  // State field for the mood picker selection.
  String selectedMood = 'Hopeful';

  final Map<String, DebugDataField> debugGeneratorVariables = {};
  final Map<String, DebugDataField> debugBackendQueries = {};
  final Map<String, FlutterFlowModel> widgetBuilderComponents = {};
  @override
  void initState(BuildContext context) {
    debugLogWidgetClass(this);
  }

  @override
  void dispose() {
    textFieldAIQuestionFocusNode?.dispose();
    textFieldAIQuestionTextController?.dispose();
  }

  @override
  WidgetClassDebugData toWidgetClassDebugData() => WidgetClassDebugData(
        widgetStates: {
          'textFieldAIQuestionText': debugSerializeParam(
            textFieldAIQuestionTextController?.text,
            ParamType.String,
            link:
                'https://app.flutterflow.io/project/rocktivate-supabase-qbw8kn?tab=uiBuilder&page=Home',
            name: 'String',
            nullable: true,
          )
        },
        generatorVariables: debugGeneratorVariables,
        backendQueries: debugBackendQueries,
        componentStates: {
          ...widgetBuilderComponents.map(
            (key, value) => MapEntry(
              key,
              value.toWidgetClassDebugData(),
            ),
          ),
        }.withoutNulls,
        link:
            'https://app.flutterflow.io/project/rocktivate-supabase-qbw8kn/tab=uiBuilder&page=Home',
        searchReference: 'reference=OgRIb21lUAFaBEhvbWU=',
        widgetClassName: 'BibleHome',
      );
}
