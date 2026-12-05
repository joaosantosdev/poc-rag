resource "aws_iam_policy" "policy" {
  for_each = var.policies
  name     = "${local.policy_prefix}${each.key}"
  policy = templatefile(each.value.file, merge({
    function_name = each.key
  }, var.template_vars))
  tags = merge(each.value.tags, local.default_tags)
}

resource "aws_iam_role" "role" {
  for_each = var.roles
  name     = "${local.role_prefix}${each.key}"
  assume_role_policy = templatefile(each.value.assume_policy_file, merge({
    function_name = each.key
  }, var.template_vars))
  tags = merge(each.value.tags, local.default_tags)
}

resource "aws_iam_role_policy_attachment" "attachment" {
  for_each   = local.role_policy_attachments
  role       = aws_iam_role.role[each.value.role].name
  policy_arn = aws_iam_policy.policy[each.value.policy].arn
}
