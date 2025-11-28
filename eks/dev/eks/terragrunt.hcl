include "root" {
  path = find_in_parent_folders("root.hcl")
}

terraform {
  source = "../../modules/eks"
}

dependency "vpc" {
  config_path = "../vpc"

  # Allows 'terragrunt validate-inputs' without having applied the dependency
  mock_outputs = {
    vpc_id             = "vpc-123456"
    private_subnet_ids = ["subnet-123456"]
  }
}

inputs = {
  cluster_name    = "eks-dev-cluster"
  cluster_version = "1.30"

  existing_vpc_details = {
    vpc_id     = dependency.vpc.outputs.vpc_id
    subnet_ids = dependency.vpc.outputs.private_subnet_ids
  }


  # Node pool essentials
  gpu_instance_type                = "g6.xlarge"
  cpu_instance_type                = "t3.xlarge"
  min_gpu_nodes                    = 2
  max_gpu_nodes                    = 5
  desired_count_gpu_nodes          = 2
  min_cpu_nodes                    = 0
  max_cpu_nodes                    = 2
  desired_count_cpu_nodes          = 1
  gpu_node_pool_root_disk_size_gb  = 512
  cpu_node_pool_root_disk_size_gb  = 512
  gpu_node_pool_root_volume_type   = "gp2"
  cpu_node_pool_root_volume_type   = "gp2"
  gpu_node_pool_delete_on_termination = true
  cpu_node_pool_delete_on_termination = true
  gpu_node_pool_additional_user_data = ""
  cpu_node_pool_additional_user_data = ""

  # Operators
  install_gpu_operator        = true
  gpu_operator_version        = "v25.3.0"
  gpu_operator_namespace      = "gpu-operator"
  gpu_operator_driver_version = "570.124.06"

  install_nim_operator   = false
  nim_operator_version   = "v1.0.1"
  nim_operator_namespace = "nim-operator"

  additional_security_group_ids         = []
  additional_node_security_groups_rules = {}
  ssh_key                                = ""

}